import std;
import distributed_election from "..";
import os;
fn main() {
    let dir = str("ballots-", random_seed()); assert(make_dir(dir)); defer delete_dir(dir);
    let p = str(dir, "/node"); var state = distributed_election::Ballot { 2, 1 };
    let req = distributed_election::Request { 3, 2, 2, 6 }; let other = distributed_election::Request { 3, 3, 2, 8 };
    assert(distributed_election::record_vote(p, state, 2, 5, req, true) == 0);
    var stale = distributed_election::Ballot { 2, 1 }; assert(distributed_election::record_vote(p, stale, 2, 5, other, true) == 5);
    var restarted = distributed_election::Ballot { .. }; assert(distributed_election::restore(p, restarted));
    assert(distributed_election::record_vote(p, restarted, 2, 5, other, true) == 3 && restarted.voted == 2);
    assert(distributed_election::record_vote(p, restarted, 2, 5, req, true) == 0);
    let behind = distributed_election::Request { 4, 3, 1, 99 };
    assert(distributed_election::record_vote(p, restarted, 2, 5, behind, true) == 4 && restarted.term == 4 && restarted.voted == 0);
    assert(distributed_election::restore(p, state) && state.term == 4 && state.voted == 0);
    let last = distributed_election::Request { 5, 3, 3, 1 };
    assert(distributed_election::record_vote(str(dir, "/missing/node"), state, 2, 5, last, true) == 5 && state.term == 4);
    assert(distributed_election::record_vote(p, state, 2, 5, last, false) == 1);
    var bytes = str(""); assert(read_file(p, bytes)); bytes[13] ^= 1; assert(write_file(p, bytes));
    assert(!distributed_election::restore(p, state) && state.term == 4 && delete_file(p));
    print("E2E OK");
}
