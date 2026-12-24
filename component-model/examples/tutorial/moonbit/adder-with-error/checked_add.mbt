///|
pub fn checked_add(
  x : UInt32,
  y : UInt32,
) -> UInt32 raise @add.ComputationError {
  @add.add(x, y).unwrap_or_error()
}
