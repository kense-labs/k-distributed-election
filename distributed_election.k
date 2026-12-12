namespace distributed_election;
import std;
import os;
import .internal.ballot_crc;
struct Ballot { term: i64 = 0, voted: u64 = 0 }
struct Request { term: i64, member: u64, last_term: i64, last_index: i64 }
fn election_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "granted"; } if rc == 1 { return "invalid voter or log"; } if rc == 2 { return "stale term"; } if rc == 3 { return "already voted"; } if rc == 4 { return "candidate behind"; } return "ballot storage failed";
}
fn position(t: i64, i: i64) -> bool { return t >= 0 && i >= 0 && ((t == 0) == (i == 0)); }
// Run on a copy when the result must be persisted before sending a reply.
fn vote_for(state: Ballot&, local_term: i64, local_index: i64, req: const Request&, eligible: bool) -> i64 {
    if !eligible || req.member == 0 || req.term < 1 || state.term < 0 || (state.term == 0 && state.voted != 0) || !position(local_term, local_index) || local_term > state.term || !position(req.last_term, req.last_index) || req.last_term > req.term { return 1; }
    if req.term < state.term { return 2; }
    if req.term > state.term { state = Ballot { req.term, 0 }; }
    if state.voted != 0 && state.voted != req.member { return 3; }
    if req.last_term < local_term || (req.last_term == local_term && req.last_index < local_index) { return 4; }
    state.voted = req.member; return 0;
}
fn encode(b: const Ballot&, buf: u8[>..]&) {
    var body = str("KVT1");
    for j in 8 { body.push(((b.term >> (8 * j)) & 255) as u8); }
    for j in 8 { body.push(((b.voted >> (8 * j)) & 255) as u8); }
    let crc = ballot_crc::checksum(body); for j in 4 { body.push(((crc >> (8 * j)) & 255) as u8); } buf.append(body);
}
fn restore(path: const u8[:], state: Ballot&) -> bool {
    if path.len == 0 || contains(path, 0) || stat_size(path, false) != 24 { return false; }
    var b = str(""); if !read_file(path, b) || b.len != 24 || b[0..4] != "KVT1" || b[11] >= 128 { return false; }
    var crc: u32 = 0; for j in 4 { crc |= (b[20 + j] as u32) << (8 * j); }
    if !ballot_crc::verify(b[0..20], crc) { return false; }
    var next = Ballot { .. }; for j in 8 { next.term |= (b[4 + j] as i64) << (8 * j); next.voted |= (b[12 + j] as u64) << (8 * j); }
    if (next.term == 0 && next.voted != 0) || next.term < state.term || (next.term == state.term && state.voted != 0 && next.voted != state.voted) { return false; }
    state = next; return true;
}
fn record_vote(path: const u8[:], state: Ballot&, local_term: i64, local_index: i64, req: const Request&, eligible: bool) -> i64 {
    var next = state; let rc = vote_for(next, local_term, local_index, req, eligible);
    if rc == 0 || next.term != state.term {
        if file_exists(path) { var disk = Ballot { .. }; if !restore(path, disk) || disk.term != state.term || disk.voted != state.voted { return 5; } }
        var bytes = str(""); encode(next, bytes);
        if path.len == 0 || contains(path, 0) || !write_file_atomic(path, bytes) { return 5; }
        state = next;
    }
    return rc;
}
