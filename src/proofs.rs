//! The proof the crate's one property holds: the result is the exact sum when it is at most 100,
//! and 100 when it is above.
//!
//! The lint pass (`clippy --cfg kani`) compiles this module against the template's shim, and the
//! real proof runs in proofs.yml. The record below is the falsification gate's form: each named
//! patch must apply, and must turn this harness red at its own assertion.

use crate::saturating_add_percent;

/// Falsification: replayable `falsifications/src.proofs.saturating_add_percent_capped.patch`, `falsifications/src.proofs.saturating_add_percent_capped.below_the_cap.patch`
#[kani::proof]
fn saturating_add_percent_capped() {
    let a: u8 = kani::any();
    let b: u8 = kani::any();
    let sum = u16::from(a) + u16::from(b);
    let expected = if sum > 100 { 100 } else { sum as u8 };
    assert_eq!(saturating_add_percent(a, b), expected);
}
