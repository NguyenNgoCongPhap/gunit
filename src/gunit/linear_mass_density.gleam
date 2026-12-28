//// Generated from Rust unit declarations. Do not edit.

import gleam/dynamic/decode
import gleam/int

/// Finite nonnegative kg_per_meter quantity; fractions are permitted.
pub opaque type KgPerMeter {
  KgPerMeter(value: Float)
}

pub type QuantityError {
  NonFinite
  Negative
}

/// Construct from kg_per_meter; refuse negative and nonfinite quantities.
pub fn kg_per_meter(value: Float) -> Result(KgPerMeter, QuantityError) {
  case value -. value == 0.0 {
    False -> Error(NonFinite)
    True ->
      case value <. 0.0 {
        True -> Error(Negative)
        False -> Ok(KgPerMeter(value))
      }
  }
}

/// Extract kg_per_meter only at a serialization or presentation boundary.
pub fn value(quantity: KgPerMeter) -> Float {
  quantity.value
}

/// Decode a kg_per_meter number through the same checked constructor.
pub fn decoder() -> decode.Decoder(KgPerMeter) {
  let integer = decode.map(decode.int, int.to_float)
  use input <- decode.then(decode.one_of(decode.float, or: [integer]))
  case kg_per_meter(input) {
    Ok(quantity) -> decode.success(quantity)
    Error(_) ->
      decode.failure(KgPerMeter(0.0), "finite nonnegative kg_per_meter")
  }
}
