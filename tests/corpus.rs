//! Every input that the fuzzer kept, and every one that once found a fault, without a fuzzer.

#![warn(missing_docs)]
#![forbid(unsafe_code)]

#[path = "../fuzz/checks/rules.rs"]
mod rules;

#[test]
fn every_kept_input_gets_the_answer_of_the_slower_way() {
    let folder = concat!(env!("CARGO_MANIFEST_DIR"), "/fuzz/corpus/rules");
    let mut count = 0;
    for file in std::fs::read_dir(folder).expect(folder) {
        rules::check(&std::fs::read(file.unwrap().path()).unwrap());
        count += 1;
    }
    assert!(count > 9, "{folder} holds only {count} inputs");
}
