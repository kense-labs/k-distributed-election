import std;
import distributed_election from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    var n = 0;
    let terms = [1, 2, 2, 2, 3]; let positions = [99, 4, 5, 6, 1]; let fresh = [false, false, true, true, true];
    for term in 3 { for voted in 4 { for id in 3 { for log in 5 { for eligible in 2 {
        var b = distributed_election::Ballot { 4, voted as u64 };
        let req = distributed_election::Request { 3 + term, (id + 1) as u64, terms[log], positions[log] };
        let rc = distributed_election::vote_for(b, 2, 5, req, eligible == 1);
        let newer = term == 2 && eligible == 1;
        let ok = eligible == 1 && term > 0 && fresh[log] && (newer || voted == 0 || voted == id + 1);
        let who = if ok { id + 1 } else { if newer { 0 } else { voted } };
        let post = b.term == (if newer { 5 } else { 4 }) && b.voted == (who as u64);
        law(n, ok, rc == 0, post); n += 1;
    } } } } }
}
