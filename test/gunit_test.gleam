//// Golden tests pinning every conversion factor in BOTH directions. A conversion
//// names the family's concrete base unit — `kilonewton_to_newton`,
//// `millimeter_to_meter` — never the word "base"; no `*_to_base` function exists.
//// Each expected value follows the factor defined and cited in the corresponding
//// `src/gunit/*` module (NIST SP 811 / ISO 80000).
////
//// A wrong factor or a typo'd divisor here is exactly the silent bug this
//// library exists to prevent. Each test drives the SAME conversion path the
//// library exposes (not a duplicated constant), so a regression in the real
//// code fails right here.

// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Cong Phap <phapnnc@daidung.vn>

import gleam/dynamic
import gleam/dynamic/decode
import gleam/float
import gleeunit
import gleeunit/should
import gunit/angle
import gunit/area
import gunit/density
import gunit/dimensionless
import gunit/force
import gunit/frequency
import gunit/inertia
import gunit/information_size
import gunit/length
import gunit/linear_mass_density
import gunit/mass
import gunit/moment
import gunit/pressure
import gunit/stiffness
import gunit/time

pub fn main() {
  gleeunit.main()
}

pub fn information_size_byte_base_test() {
  let assert Ok(quantity) = information_size.bytes(0.25)
  quantity |> information_size.value |> should.equal(0.25)
  let assert Ok(converted) = information_size.from_bytes(0.25)
  converted |> information_size.to_bytes |> should.equal(0.25)
}

pub fn information_size_binary_forward_test() {
  let assert Ok(kibibyte) = information_size.from_kibibytes(1.0)
  kibibyte |> information_size.to_bytes |> should.equal(1024.0)
  let assert Ok(mebibyte) = information_size.from_mebibytes(1.0)
  mebibyte |> information_size.to_bytes |> should.equal(1_048_576.0)
  let assert Ok(gibibyte) = information_size.from_gibibytes(1.0)
  gibibyte |> information_size.to_bytes |> should.equal(1_073_741_824.0)
  let assert Ok(tebibyte) = information_size.from_tebibytes(1.0)
  tebibyte |> information_size.to_bytes |> should.equal(1_099_511_627_776.0)
}

pub fn information_size_binary_inverse_test() {
  let assert Ok(quantity) = information_size.from_bytes(1_099_511_627_776.0)
  quantity |> information_size.to_kibibytes |> should.equal(1_073_741_824.0)
  quantity |> information_size.to_mebibytes |> should.equal(1_048_576.0)
  quantity |> information_size.to_gibibytes |> should.equal(1024.0)
  quantity |> information_size.to_tebibytes |> should.equal(1.0)
}

pub fn information_size_fractional_roundtrip_test() {
  let assert Ok(quantity) = information_size.from_kibibytes(0.5)
  quantity |> information_size.value |> should.equal(512.0)
  quantity |> information_size.to_kibibytes |> should.equal(0.5)
}

pub fn information_size_zero_test() {
  let assert Ok(quantity) = information_size.bytes(0.0)
  quantity |> information_size.to_bytes |> should.equal(0.0)
  quantity |> information_size.to_tebibytes |> should.equal(0.0)
}

pub fn information_size_negative_test() {
  information_size.bytes(-1.0) |> should.equal(Error(information_size.Negative))
  information_size.from_bytes(-1.0)
  |> should.equal(Error(information_size.Negative))
  information_size.from_kibibytes(-1.0)
  |> should.equal(Error(information_size.Negative))
  information_size.from_mebibytes(-1.0)
  |> should.equal(Error(information_size.Negative))
  information_size.from_gibibytes(-1.0)
  |> should.equal(Error(information_size.Negative))
  information_size.from_tebibytes(-1.0)
  |> should.equal(Error(information_size.Negative))
}

pub fn information_size_overflow_test() {
  let maximum = 1.7976931348623157e308
  information_size.from_kibibytes(maximum)
  |> should.equal(Error(information_size.NonFinite))
  information_size.from_mebibytes(maximum)
  |> should.equal(Error(information_size.NonFinite))
  information_size.from_gibibytes(maximum)
  |> should.equal(Error(information_size.NonFinite))
  information_size.from_tebibytes(maximum)
  |> should.equal(Error(information_size.NonFinite))
  information_size.from_kibibytes(-1.7976931348623157e308)
  |> should.equal(Error(information_size.Negative))
  let assert Ok(quantity) = information_size.from_bytes(maximum)
  quantity |> information_size.to_bytes |> should.equal(maximum)
}

pub fn information_size_decoder_test() {
  let assert Ok(quantity) =
    decode.run(dynamic.float(512.0), information_size.decoder())
  quantity |> information_size.value |> should.equal(512.0)
  let assert Error(_) =
    decode.run(dynamic.float(-1.0), information_size.decoder())
  let assert Error(_) =
    decode.run(dynamic.string("512"), information_size.decoder())
  Nil
}

/// True when two floats agree within a tight relative tolerance.
fn close(actual: Float, expected: Float) -> Bool {
  let tol = 1.0e-12 +. float.absolute_value(expected) *. 1.0e-12
  float.absolute_value(actual -. expected) <. tol
}

// ── LENGTH (base: meter) ───────────────────────────────────────────────────

pub fn millimeter_forward_test() {
  // 1 mm = 0.001 m (SI).
  length.millimeter(1.0)
  |> length.millimeter_to_meter
  |> length.meter_value
  |> close(0.001)
  |> should.be_true
}

pub fn millimeter_inverse_test() {
  // 0.001 m = 1 mm.
  length.meter(0.001)
  |> length.meter_to_millimeter
  |> length.millimeter_value
  |> close(1.0)
  |> should.be_true
}

pub fn centimeter_forward_test() {
  // 1 cm = 0.01 m (SI).
  length.centimeter(1.0)
  |> length.centimeter_to_meter
  |> length.meter_value
  |> close(0.01)
  |> should.be_true
}

pub fn centimeter_inverse_test() {
  // 0.01 m = 1 cm.
  length.meter(0.01)
  |> length.meter_to_centimeter
  |> length.centimeter_value
  |> close(1.0)
  |> should.be_true
}

pub fn inch_forward_test() {
  // 1 in = 0.0254 m (exact, international yard-and-pound agreement 1959).
  length.inch(1.0)
  |> length.inch_to_meter
  |> length.meter_value
  |> close(0.0254)
  |> should.be_true
}

pub fn inch_inverse_test() {
  // 0.0254 m = 1 in.
  length.meter(0.0254)
  |> length.meter_to_inch
  |> length.inch_value
  |> close(1.0)
  |> should.be_true
}

pub fn foot_forward_test() {
  // 1 ft = 0.3048 m (exact, = 12 in).
  length.foot(1.0)
  |> length.foot_to_meter
  |> length.meter_value
  |> close(0.3048)
  |> should.be_true
}

pub fn foot_inverse_test() {
  // 0.3048 m = 1 ft.
  length.meter(0.3048)
  |> length.meter_to_foot
  |> length.foot_value
  |> close(1.0)
  |> should.be_true
}

pub fn length_round_trip_test() {
  // mm -> m -> mm returns the original.
  let original = 6000.0
  length.millimeter(original)
  |> length.millimeter_to_meter
  |> length.meter_to_millimeter
  |> length.millimeter_value
  |> close(original)
  |> should.be_true
}

pub fn length_arithmetic_test() {
  // (2 m + 3 m) scaled by 1.5 = 7.5 m.
  length.add(length.meter(2.0), length.meter(3.0))
  |> length.scale(1.5)
  |> length.meter_value
  |> close(7.5)
  |> should.be_true
}

// ── FORCE (base: newton) ───────────────────────────────────────────────────

pub fn kilonewton_forward_test() {
  // 1 kN = 1000 N.
  force.kilonewton(1.0)
  |> force.kilonewton_to_newton
  |> force.newton_value
  |> close(1000.0)
  |> should.be_true
}

pub fn kilonewton_inverse_test() {
  // 1000 N = 1 kN.
  force.newton(1000.0)
  |> force.newton_to_kilonewton
  |> force.kilonewton_value
  |> close(1.0)
  |> should.be_true
}

pub fn meganewton_forward_test() {
  // 1 MN = 1 000 000 N.
  force.meganewton(1.0)
  |> force.meganewton_to_newton
  |> force.newton_value
  |> close(1_000_000.0)
  |> should.be_true
}

pub fn meganewton_inverse_test() {
  force.newton(1_000_000.0)
  |> force.newton_to_meganewton
  |> force.meganewton_value
  |> close(1.0)
  |> should.be_true
}

pub fn kilogram_force_forward_test() {
  // 1 kgf = 9.80665 N (standard gravity g0, exact by definition).
  force.kilogram_force(1.0)
  |> force.kilogram_force_to_newton
  |> force.newton_value
  |> close(9.80665)
  |> should.be_true
}

pub fn kilogram_force_inverse_test() {
  force.newton(9.80665)
  |> force.newton_to_kilogram_force
  |> force.kilogram_force_value
  |> close(1.0)
  |> should.be_true
}

pub fn tonne_force_forward_test() {
  // 1 tonne-force = 1000 kgf = 9806.65 N.
  force.tonne_force(1.0)
  |> force.tonne_force_to_newton
  |> force.newton_value
  |> close(9806.65)
  |> should.be_true
}

pub fn tonne_force_inverse_test() {
  force.newton(9806.65)
  |> force.newton_to_tonne_force
  |> force.tonne_force_value
  |> close(1.0)
  |> should.be_true
}

pub fn pound_force_forward_test() {
  // 1 lbf = 4.4482216152605 N (exact: avoirdupois pound x standard gravity).
  force.pound_force(1.0)
  |> force.pound_force_to_newton
  |> force.newton_value
  |> close(4.4482216152605)
  |> should.be_true
}

pub fn pound_force_inverse_test() {
  force.newton(4.4482216152605)
  |> force.newton_to_pound_force
  |> force.pound_force_value
  |> close(1.0)
  |> should.be_true
}

pub fn kip_force_forward_test() {
  // 1 kip = 1000 lbf = 4448.2216152605 N.
  force.kip_force(1.0)
  |> force.kip_force_to_newton
  |> force.newton_value
  |> close(4448.2216152605)
  |> should.be_true
}

pub fn kip_force_inverse_test() {
  force.newton(4448.2216152605)
  |> force.newton_to_kip_force
  |> force.kip_force_value
  |> close(1.0)
  |> should.be_true
}

pub fn force_arithmetic_test() {
  // 3 N + 4 N - 2 N = 5 N.
  force.subtract(
    force.add(force.newton(3.0), force.newton(4.0)),
    force.newton(2.0),
  )
  |> force.newton_value
  |> close(5.0)
  |> should.be_true
}

// ── PRESSURE (base: pascal) ────────────────────────────────────────────────

pub fn kilopascal_forward_test() {
  // 1 kPa = 1000 Pa.
  pressure.kilopascal(1.0)
  |> pressure.kilopascal_to_pascal
  |> pressure.pascal_value
  |> close(1000.0)
  |> should.be_true
}

pub fn kilopascal_inverse_test() {
  pressure.pascal(1000.0)
  |> pressure.pascal_to_kilopascal
  |> pressure.kilopascal_value
  |> close(1.0)
  |> should.be_true
}

pub fn megapascal_forward_test() {
  // 1 MPa = 1 000 000 Pa = 1 N/mm2.
  pressure.megapascal(1.0)
  |> pressure.megapascal_to_pascal
  |> pressure.pascal_value
  |> close(1_000_000.0)
  |> should.be_true
}

pub fn megapascal_inverse_test() {
  pressure.pascal(1_000_000.0)
  |> pressure.pascal_to_megapascal
  |> pressure.megapascal_value
  |> close(1.0)
  |> should.be_true
}

pub fn gigapascal_forward_test() {
  // 1 GPa = 1e9 Pa.
  pressure.gigapascal(1.0)
  |> pressure.gigapascal_to_pascal
  |> pressure.pascal_value
  |> close(1_000_000_000.0)
  |> should.be_true
}

pub fn gigapascal_inverse_test() {
  pressure.pascal(1_000_000_000.0)
  |> pressure.pascal_to_gigapascal
  |> pressure.gigapascal_value
  |> close(1.0)
  |> should.be_true
}

pub fn kgf_per_cm2_forward_test() {
  // 1 kgf/cm2 = 98066.5 Pa = 0.0980665 MPa.
  pressure.kgf_per_cm2(1.0)
  |> pressure.kgf_per_cm2_to_pascal
  |> pressure.pascal_value
  |> close(98_066.5)
  |> should.be_true
}

pub fn kgf_per_cm2_inverse_test() {
  pressure.pascal(98_066.5)
  |> pressure.pascal_to_kgf_per_cm2
  |> pressure.kgf_per_cm2_value
  |> close(1.0)
  |> should.be_true
}

pub fn kgf_per_cm2_cross_module_anchor_test() {
  // Consistency anchor: kgf/cm2 must equal (kgf force) / (cm x cm area),
  // derived through the force and length modules. Catches a g0 drift in ANY of
  // the three modules.
  let kgf_in_n =
    force.kilogram_force(1.0)
    |> force.kilogram_force_to_newton
    |> force.newton_value
  let cm_in_m =
    length.centimeter(1.0) |> length.centimeter_to_meter |> length.meter_value
  let expected_pa = kgf_in_n /. { cm_in_m *. cm_in_m }
  pressure.kgf_per_cm2(1.0)
  |> pressure.kgf_per_cm2_to_pascal
  |> pressure.pascal_value
  |> close(expected_pa)
  |> should.be_true
}

pub fn pressure_scale_test() {
  // 250 kPa scaled by 4 = 1 MPa = 1 000 000 Pa.
  pressure.kilopascal(250.0)
  |> pressure.kilopascal_to_pascal
  |> pressure.scale(4.0)
  |> pressure.pascal_value
  |> close(1_000_000.0)
  |> should.be_true
}

// ── MOMENT (base: newton-meter) ────────────────────────────────────────────

pub fn kilonewton_meter_forward_test() {
  // 1 kN.m = 1000 N.m.
  moment.kilonewton_meter(1.0)
  |> moment.kilonewton_meter_to_newton_meter
  |> moment.newton_meter_value
  |> close(1000.0)
  |> should.be_true
}

pub fn kilonewton_meter_inverse_test() {
  moment.newton_meter(1000.0)
  |> moment.newton_meter_to_kilonewton_meter
  |> moment.kilonewton_meter_value
  |> close(1.0)
  |> should.be_true
}

pub fn kilogram_force_meter_forward_test() {
  // 1 kgf.m = 9.80665 N.m.
  moment.kilogram_force_meter(1.0)
  |> moment.kilogram_force_meter_to_newton_meter
  |> moment.newton_meter_value
  |> close(9.80665)
  |> should.be_true
}

pub fn kilogram_force_meter_inverse_test() {
  moment.newton_meter(9.80665)
  |> moment.newton_meter_to_kilogram_force_meter
  |> moment.kilogram_force_meter_value
  |> close(1.0)
  |> should.be_true
}

pub fn tonne_force_meter_forward_test() {
  // 1 tonne-force.m = 9806.65 N.m.
  moment.tonne_force_meter(1.0)
  |> moment.tonne_force_meter_to_newton_meter
  |> moment.newton_meter_value
  |> close(9806.65)
  |> should.be_true
}

pub fn tonne_force_meter_inverse_test() {
  moment.newton_meter(9806.65)
  |> moment.newton_meter_to_tonne_force_meter
  |> moment.tonne_force_meter_value
  |> close(1.0)
  |> should.be_true
}

pub fn pound_foot_forward_test() {
  // 1 lbf.ft = 1.3558179483314004 N.m (4.4482216152605 N x 0.3048 m).
  moment.pound_foot(1.0)
  |> moment.pound_foot_to_newton_meter
  |> moment.newton_meter_value
  |> close(1.3558179483314004)
  |> should.be_true
}

pub fn pound_foot_inverse_test() {
  moment.newton_meter(1.3558179483314004)
  |> moment.newton_meter_to_pound_foot
  |> moment.pound_foot_value
  |> close(1.0)
  |> should.be_true
}

pub fn kip_foot_forward_test() {
  // 1 kip.ft = 1000 lbf.ft = 1355.8179483314004 N.m.
  moment.kip_foot(1.0)
  |> moment.kip_foot_to_newton_meter
  |> moment.newton_meter_value
  |> close(1355.8179483314004)
  |> should.be_true
}

pub fn kip_foot_inverse_test() {
  moment.newton_meter(1355.8179483314004)
  |> moment.newton_meter_to_kip_foot
  |> moment.kip_foot_value
  |> close(1.0)
  |> should.be_true
}

pub fn moment_add_test() {
  // 120 kN.m + 80 kN.m = 200 kN.m = 200000 N.m.
  moment.add(
    moment.kilonewton_meter(120.0) |> moment.kilonewton_meter_to_newton_meter,
    moment.kilonewton_meter(80.0) |> moment.kilonewton_meter_to_newton_meter,
  )
  |> moment.newton_meter_value
  |> close(200_000.0)
  |> should.be_true
}

// ── ANGLE (base: radian) ───────────────────────────────────────────────────

pub fn degree_forward_test() {
  // 1 deg = pi/180 rad.
  angle.degree(1.0)
  |> angle.degree_to_radian
  |> angle.radian_value
  |> close(0.017453292519943295)
  |> should.be_true
}

pub fn degree_inverse_test() {
  angle.radian(0.017453292519943295)
  |> angle.radian_to_degree
  |> angle.degree_value
  |> close(1.0)
  |> should.be_true
}

pub fn degree_half_turn_test() {
  // 180 deg = pi rad.
  let pi = 3.141592653589793
  angle.degree(180.0)
  |> angle.degree_to_radian
  |> angle.radian_value
  |> close(pi)
  |> should.be_true
}

pub fn angle_round_trip_test() {
  let original = 33.7
  angle.degree(original)
  |> angle.degree_to_radian
  |> angle.radian_to_degree
  |> angle.degree_value
  |> close(original)
  |> should.be_true
}

pub fn angle_add_test() {
  // 30 deg + 60 deg = 90 deg = pi/2 rad.
  let half_pi = 1.5707963267948966
  angle.add(
    angle.degree(30.0) |> angle.degree_to_radian,
    angle.degree(60.0) |> angle.degree_to_radian,
  )
  |> angle.radian_value
  |> close(half_pi)
  |> should.be_true
}

pub fn force_scale_test() {
  // 10 N x 2.5 = 25 N.
  force.scale(force.newton(10.0), 2.5)
  |> force.newton_value
  |> close(25.0)
  |> should.be_true
}

pub fn length_subtract_test() {
  // 5 m - 2 m = 3 m.
  length.subtract(length.meter(5.0), length.meter(2.0))
  |> length.meter_value
  |> close(3.0)
  |> should.be_true
}

pub fn pressure_add_subtract_test() {
  // (100 + 50 - 30) Pa = 120 Pa.
  pressure.subtract(
    pressure.add(pressure.pascal(100.0), pressure.pascal(50.0)),
    pressure.pascal(30.0),
  )
  |> pressure.pascal_value
  |> close(120.0)
  |> should.be_true
}

pub fn moment_subtract_scale_test() {
  // (10 - 4) N.m x 2 = 12 N.m.
  moment.scale(
    moment.subtract(moment.newton_meter(10.0), moment.newton_meter(4.0)),
    2.0,
  )
  |> moment.newton_meter_value
  |> close(12.0)
  |> should.be_true
}

pub fn angle_subtract_scale_test() {
  // (3 - 1) rad x 0.5 = 1 rad.
  angle.scale(angle.subtract(angle.radian(3.0), angle.radian(1.0)), 0.5)
  |> angle.radian_value
  |> close(1.0)
  |> should.be_true
}

// ── AREA (base: square meter) ──────────────────────────────────────────────

pub fn square_millimeter_forward_test() {
  // 1 mm2 = (0.001 m)^2 = 1e-6 m2.
  area.square_millimeter(1.0)
  |> area.square_millimeter_to_square_meter
  |> area.square_meter_value
  |> close(0.000001)
  |> should.be_true
}

pub fn square_millimeter_inverse_test() {
  area.square_meter(0.000001)
  |> area.square_meter_to_square_millimeter
  |> area.square_millimeter_value
  |> close(1.0)
  |> should.be_true
}

pub fn square_centimeter_forward_test() {
  // 1 cm2 = (0.01 m)^2 = 1e-4 m2.
  area.square_centimeter(1.0)
  |> area.square_centimeter_to_square_meter
  |> area.square_meter_value
  |> close(0.0001)
  |> should.be_true
}

pub fn square_centimeter_inverse_test() {
  area.square_meter(0.0001)
  |> area.square_meter_to_square_centimeter
  |> area.square_centimeter_value
  |> close(1.0)
  |> should.be_true
}

pub fn area_cross_module_anchor_test() {
  // 1 cm2 must equal (1 cm in m)^2, derived through the length module — catches
  // a drift between the area factor and the length factor it squares.
  let cm_in_m =
    length.centimeter(1.0) |> length.centimeter_to_meter |> length.meter_value
  area.square_centimeter(1.0)
  |> area.square_centimeter_to_square_meter
  |> area.square_meter_value
  |> close(cm_in_m *. cm_in_m)
  |> should.be_true
}

pub fn area_arithmetic_test() {
  // (2 + 3) m2 scaled by 1.5 = 7.5 m2.
  area.add(area.square_meter(2.0), area.square_meter(3.0))
  |> area.scale(1.5)
  |> area.square_meter_value
  |> close(7.5)
  |> should.be_true
}

// ── MASS (base: kilogram) ──────────────────────────────────────────────────

pub fn gram_forward_test() {
  // 1 g = 0.001 kg.
  mass.gram(1.0)
  |> mass.gram_to_kilogram
  |> mass.kilogram_value
  |> close(0.001)
  |> should.be_true
}

pub fn gram_inverse_test() {
  mass.kilogram(0.001)
  |> mass.kilogram_to_gram
  |> mass.gram_value
  |> close(1.0)
  |> should.be_true
}

pub fn tonne_forward_test() {
  // 1 t = 1000 kg (metric tonne).
  mass.tonne(1.0)
  |> mass.tonne_to_kilogram
  |> mass.kilogram_value
  |> close(1000.0)
  |> should.be_true
}

pub fn tonne_inverse_test() {
  mass.kilogram(1000.0)
  |> mass.kilogram_to_tonne
  |> mass.tonne_value
  |> close(1.0)
  |> should.be_true
}

pub fn mass_tonne_gram_anchor_test() {
  // 1 tonne = 1e6 g, reconciled through the kilogram base.
  let g_in_kg =
    mass.gram(1_000_000.0) |> mass.gram_to_kilogram |> mass.kilogram_value
  mass.tonne(1.0)
  |> mass.tonne_to_kilogram
  |> mass.kilogram_value
  |> close(g_in_kg)
  |> should.be_true
}

pub fn mass_arithmetic_test() {
  // (1500 + 500 - 1000) kg scaled by 2 = 2000 kg.
  mass.scale(
    mass.subtract(
      mass.add(mass.kilogram(1500.0), mass.kilogram(500.0)),
      mass.kilogram(1000.0),
    ),
    2.0,
  )
  |> mass.kilogram_value
  |> close(2000.0)
  |> should.be_true
}

// ── DENSITY (base: KgPerMCubed) ────────────────────────────────────────────

pub fn kg_per_mm_cubed_forward_test() {
  // 1 kg/mm3 = 1e9 kg/m3.
  density.kg_per_mm_cubed(1.0)
  |> density.kg_per_mm_cubed_to_kg_per_m_cubed
  |> density.kg_per_m_cubed_value
  |> close(1_000_000_000.0)
  |> should.be_true
}

pub fn kg_per_mm_cubed_inverse_test() {
  // 1e9 kg/m3 = 1 kg/mm3.
  density.kg_per_m_cubed(1_000_000_000.0)
  |> density.kg_per_m_cubed_to_kg_per_mm_cubed
  |> density.kg_per_mm_cubed_value
  |> close(1.0)
  |> should.be_true
}

pub fn ton_per_m_cubed_forward_test() {
  // 1 t/m3 = 1000 kg/m3.
  density.ton_per_m_cubed(1.0)
  |> density.ton_per_m_cubed_to_kg_per_m_cubed
  |> density.kg_per_m_cubed_value
  |> close(1000.0)
  |> should.be_true
}

pub fn ton_per_m_cubed_inverse_test() {
  // 1000 kg/m3 = 1 t/m3.
  density.kg_per_m_cubed(1000.0)
  |> density.kg_per_m_cubed_to_ton_per_m_cubed
  |> density.ton_per_m_cubed_value
  |> close(1.0)
  |> should.be_true
}

pub fn density_arithmetic_test() {
  // (7000 + 1000 - 500) kg/m3 scaled by 2 = 15000 kg/m3.
  density.scale(
    density.subtract(
      density.add(
        density.kg_per_m_cubed(7000.0),
        density.kg_per_m_cubed(1000.0),
      ),
      density.kg_per_m_cubed(500.0),
    ),
    2.0,
  )
  |> density.kg_per_m_cubed_value
  |> close(15_000.0)
  |> should.be_true
}

// ── TIME (base: Second) ────────────────────────────────────────────────────

pub fn millisecond_forward_test() {
  // 1 ms = 0.001 s.
  time.millisecond(1.0)
  |> time.millisecond_to_second
  |> time.second_value
  |> close(0.001)
  |> should.be_true
}

pub fn millisecond_inverse_test() {
  // 0.001 s = 1 ms.
  time.second(0.001)
  |> time.second_to_millisecond
  |> time.millisecond_value
  |> close(1.0)
  |> should.be_true
}

pub fn millisecond_whole_count_is_exact_test() {
  // 9 ms is exactly the Float 0.009 s; multiplying by 0.001 gives 0.009000000000000001.
  time.millisecond(9.0)
  |> time.millisecond_to_second
  |> time.second_value
  |> should.equal(0.009)
}

pub fn minute_forward_test() {
  // 1 min = 60 s.
  time.minute(1.0)
  |> time.minute_to_second
  |> time.second_value
  |> close(60.0)
  |> should.be_true
}

pub fn minute_inverse_test() {
  // 90 s = 1.5 min.
  time.second(90.0)
  |> time.second_to_minute
  |> time.minute_value
  |> close(1.5)
  |> should.be_true
}

pub fn hour_forward_test() {
  // 1 h = 3600 s.
  time.hour(1.0)
  |> time.hour_to_second
  |> time.second_value
  |> close(3600.0)
  |> should.be_true
}

pub fn hour_inverse_test() {
  // 5400 s = 1.5 h.
  time.second(5400.0)
  |> time.second_to_hour
  |> time.hour_value
  |> close(1.5)
  |> should.be_true
}

pub fn day_forward_test() {
  // 1 d = 86 400 s.
  time.day(1.0)
  |> time.day_to_second
  |> time.second_value
  |> close(86_400.0)
  |> should.be_true
}

pub fn day_inverse_test() {
  // 129 600 s = 1.5 d.
  time.second(129_600.0)
  |> time.second_to_day
  |> time.day_value
  |> close(1.5)
  |> should.be_true
}

pub fn time_arithmetic_test() {
  // (2 s + 3 s) scaled by 1.5 = 7.5 s.
  time.add(time.second(2.0), time.second(3.0))
  |> time.scale(1.5)
  |> time.second_value
  |> close(7.5)
  |> should.be_true
}

// ── INERTIA (single display unit: mm4) ────────────────────────────────────

pub fn inertia_roundtrip_test() {
  // The value survives the brand unchanged; the brand is the point.
  inertia.mm4(1.2345e8)
  |> inertia.mm4_value
  |> close(1.2345e8)
  |> should.be_true
}

pub fn inertia_arithmetic_test() {
  // (2e6 + 3e6) mm4 scaled by 0.5 = 2.5e6 mm4.
  inertia.add(inertia.mm4(2.0e6), inertia.mm4(3.0e6))
  |> inertia.scale(0.5)
  |> inertia.mm4_value
  |> close(2.5e6)
  |> should.be_true
}

// ── FREQUENCY (single display unit: Hz) ───────────────────────────────────

pub fn frequency_roundtrip_test() {
  frequency.hz(3.14)
  |> frequency.hz_value
  |> close(3.14)
  |> should.be_true
}

pub fn frequency_arithmetic_test() {
  // (1.5 Hz + 0.5 Hz) scaled by 2 = 4 Hz.
  frequency.add(frequency.hz(1.5), frequency.hz(0.5))
  |> frequency.scale(2.0)
  |> frequency.hz_value
  |> close(4.0)
  |> should.be_true
}

// ── STIFFNESS (two unrelated dimensions, no conversion) ───────────────────

pub fn stiffness_translation_roundtrip_test() {
  stiffness.kn_per_m(1.0e5)
  |> stiffness.kn_per_m_value
  |> close(1.0e5)
  |> should.be_true
}

pub fn stiffness_rotation_roundtrip_test() {
  stiffness.kn_m_per_rad(2.5e4)
  |> stiffness.kn_m_per_rad_value
  |> close(2.5e4)
  |> should.be_true
}

// ── DIMENSIONLESS (four semantic brands over one primitive) ───────────────

pub fn dimensionless_roundtrip_test() {
  dimensionless.ratio(0.87)
  |> dimensionless.ratio_value
  |> close(0.87)
  |> should.be_true

  dimensionless.slenderness(120.0)
  |> dimensionless.slenderness_value
  |> close(120.0)
  |> should.be_true

  dimensionless.fraction(0.42)
  |> dimensionless.fraction_value
  |> close(0.42)
  |> should.be_true

  dimensionless.participation_pct(93.5)
  |> dimensionless.participation_pct_value
  |> close(93.5)
  |> should.be_true
}

// ── SUBTRACT, the arithmetic half four families promised and none exercised ──
// Each of these families ships `subtract` and its catalog entry accepts add,
// subtract, and scale. Only add and scale were driven, so removing `subtract`
// would have left the suite green while the stated contract broke.

pub fn area_subtract_test() {
  // 5 m2 - 2 m2 = 3 m2.
  area.subtract(area.square_meter(5.0), area.square_meter(2.0))
  |> area.square_meter_value
  |> close(3.0)
  |> should.be_true
}

pub fn time_subtract_test() {
  // 5 s - 2 s = 3 s.
  time.subtract(time.second(5.0), time.second(2.0))
  |> time.second_value
  |> close(3.0)
  |> should.be_true
}

pub fn inertia_subtract_test() {
  // 5e6 mm4 - 2e6 mm4 = 3e6 mm4.
  inertia.subtract(inertia.mm4(5.0e6), inertia.mm4(2.0e6))
  |> inertia.mm4_value
  |> close(3.0e6)
  |> should.be_true
}

pub fn frequency_subtract_test() {
  // 5 Hz - 2 Hz = 3 Hz.
  frequency.subtract(frequency.hz(5.0), frequency.hz(2.0))
  |> frequency.hz_value
  |> close(3.0)
  |> should.be_true
}

// reason: this family accepts checked source values, including fractional kg/m.
pub fn linear_mass_density_value_test() {
  let assert Ok(zero) = linear_mass_density.kg_per_meter(0.0)
  linear_mass_density.value(zero) |> should.equal(0.0)
  let assert Ok(quantity) = linear_mass_density.kg_per_meter(18.375)
  linear_mass_density.value(quantity) |> should.equal(18.375)
  let decoder = linear_mass_density.decoder()
  decode.run(dynamic.int(0), decoder) |> should.equal(Ok(zero))
  let assert Ok(whole) = linear_mass_density.kg_per_meter(18.0)
  decode.run(dynamic.int(18), decoder) |> should.equal(Ok(whole))
  decode.run(dynamic.float(0.0), decoder) |> should.equal(Ok(zero))
  decode.run(dynamic.float(18.375), decoder) |> should.equal(Ok(quantity))
}

// reason: neither a negative value nor a numeric string is a valid wire quantity.
pub fn linear_mass_density_refusal_test() {
  linear_mass_density.kg_per_meter(-1.0)
  |> should.equal(Error(linear_mass_density.Negative))
  let decoder = linear_mass_density.decoder()
  let assert Error(_) = decode.run(dynamic.int(-1), decoder)
  let assert Error(_) = decode.run(dynamic.float(-1.0), decoder)
  let assert Error(_) = decode.run(dynamic.string("18.375"), decoder)
  Nil
}

// reason: BEAM arithmetic raises on overflow before the constructor can check it.
@target(javascript)
pub fn linear_mass_density_nonfinite_test() {
  let infinity = 1.7976931348623157e308 *. 2.0
  linear_mass_density.kg_per_meter(infinity)
  |> should.equal(Error(linear_mass_density.NonFinite))
  linear_mass_density.kg_per_meter(infinity -. infinity)
  |> should.equal(Error(linear_mass_density.NonFinite))
  let assert Error(_) =
    decode.run(dynamic.float(infinity), linear_mass_density.decoder())
  Nil
}
