/-
Citation metadata pinned to the eCFR versioner snapshot of 2026-12-03.
SHA-256 digests are those written by tools/fetch_ecfr.py to data/ecfr/manifest.json.
-/
namespace FoodLaw

structure Citation where
  cfrTitle   : Nat := 21
  part       : Nat
  sec        : String
  sub        : String
  ecfrDate   : String
  ecfrSha256 : String
  quote      : String
  deriving Repr, DecidableEq, Inhabited

namespace Cite

def ecfrDate : String := "2026-12-03"

def sha113_3   : String := "1e0dc904dcf219d73af3b44b3541765ef84d0d16395f267564ca0217a672c45b"
def sha114_3   : String := "c9a33f5d32eb8dab4f13781259e11b67c6cef69dd411449518204ef22171aa33"
def sha117_3   : String := "335095b919f377717d37eddd93b77e22bb68577542862834238965000bd72446"
def sha117_5   : String := "19eb1c557a1c1efcda6dccf89aa29d0d4caee77f23e360284c8ee5a426783116"
def sha117_201 : String := "e6961a3e17ef67933582114cbb7912f4593ae121dccafe24c06c14c669c7bff0"

def c113_3n : Citation :=
  { part := 113, sec := "113.3", sub := "n", ecfrDate, ecfrSha256 := sha113_3,
    quote := "Low-acid foods means any foods, other than alcoholic beverages, with a finished equilibrium pH greater than 4.6 and a water activity (aw) greater than 0.85. Tomatoes and tomato products having a finished equilibrium pH less than 4.7 are not classed as low-acid foods." }

def c113_3e : Citation :=
  { part := 113, sec := "113.3", sub := "e", ecfrDate, ecfrSha256 := sha113_3,
    quote := "Commercial sterility ... renders the food free of microorganisms capable of reproducing in the food under normal nonrefrigerated conditions of storage and distribution ..." }

def c114_3a : Citation :=
  { part := 114, sec := "114.3", sub := "a", ecfrDate, ecfrSha256 := sha114_3,
    quote := "Acid foods means foods that have a natural pH of 4.6 or below." }

def c114_3b : Citation :=
  { part := 114, sec := "114.3", sub := "b", ecfrDate, ecfrSha256 := sha114_3,
    quote := "Acidified foods means low-acid foods to which acid(s) or acid food(s) are added ... They have a water activity (aw) greater than 0.85 and have a finished equilibrium pH of 4.6 or below." }

def c114_3d : Citation :=
  { part := 114, sec := "114.3", sub := "d", ecfrDate, ecfrSha256 := sha114_3,
    quote := "Low-acid foods means any foods, other than alcoholic beverages, with a finished equilibrium pH greater than 4.6 and a water activity (aw) greater than 0.85. Tomatoes and tomato products having a finished equilibrium pH less than 4.7 are not classed as low-acid foods." }

def c117_3 : Citation :=
  { part := 117, sec := "117.3", sub := "Qualified facility; Very small business", ecfrDate, ecfrSha256 := sha117_3,
    quote := "Very small business means ... averaging less than $1,000,000, adjusted for inflation, per year, during the 3-year period preceding the applicable calendar year in sales of human food plus the market value of human food manufactured, processed, packed, or held without sale ..." }

def c117_5a : Citation :=
  { part := 117, sec := "117.5", sub := "a", ecfrDate, ecfrSha256 := sha117_5,
    quote := "Except as provided by subpart E of this part, subparts C and G of this part do not apply to a qualified facility." }

def c117_5b : Citation :=
  { part := 117, sec := "117.5", sub := "b", ecfrDate, ecfrSha256 := sha117_5,
    quote := "Subparts C and G of this part do not apply with respect to activities that are subject to part 123 ... if you are required to comply with, and are in compliance with, part 123 ..." }

def c117_5c : Citation :=
  { part := 117, sec := "117.5", sub := "c", ecfrDate, ecfrSha256 := sha117_5,
    quote := "Subparts C and G of this part do not apply with respect to activities that are subject to part 120 ... if you are required to comply with, and are in compliance with, part 120 ..." }

def c117_5d : Citation :=
  { part := 117, sec := "117.5", sub := "d", ecfrDate, ecfrSha256 := sha117_5,
    quote := "The exemption in paragraph (d)(1) of this section is applicable only with respect to the microbiological hazards that are regulated under part 113 of this chapter." }

def c117_5e : Citation :=
  { part := 117, sec := "117.5", sub := "e", ecfrDate, ecfrSha256 := sha117_5,
    quote := "Subparts C and G do not apply to any facility with regard to the manufacturing, processing, packaging, or holding of a dietary supplement that is in compliance with ... part 111 ... and section 761 ..." }

def c117_5f : Citation :=
  { part := 117, sec := "117.5", sub := "f", ecfrDate, ecfrSha256 := sha117_5,
    quote := "Subparts C and G of this part do not apply to activities of a facility that are subject to section 419 of the Federal Food, Drug, and Cosmetic Act (Standards for Produce Safety)." }

def c117_5i : Citation :=
  { part := 117, sec := "117.5", sub := "i", ecfrDate, ecfrSha256 := sha117_5,
    quote := "Subparts C and G of this part do not apply with respect to alcoholic beverages at a facility that meets the following two conditions ..." }

def c117_5j : Citation :=
  { part := 117, sec := "117.5", sub := "j", ecfrDate, ecfrSha256 := sha117_5,
    quote := "Subparts C and G of this part do not apply to facilities that are solely engaged in the storage of raw agricultural commodities (other than fruits and vegetables) intended for further distribution or processing." }

def c117_5k : Citation :=
  { part := 117, sec := "117.5", sub := "k", ecfrDate, ecfrSha256 := sha117_5,
    quote := "Except as provided by paragraph (k)(2) of this section, subpart B of this part does not apply to any of the following ..." }

def c117_201 : Citation :=
  { part := 117, sec := "117.201", sub := "a", ecfrDate, ecfrSha256 := sha117_201,
    quote := "A qualified facility must submit the following attestations to FDA: (1) An attestation that the facility is a qualified facility as defined in § 117.3. ... and (2)(i) An attestation that you have identified the potential hazards ... or (ii) An attestation that the facility is in compliance with State, local, county, tribal, or other applicable non-Federal food safety law ..." }

end Cite
end FoodLaw
