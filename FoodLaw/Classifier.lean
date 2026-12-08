/- Unified resolver: (Product × Facility × CalendarThresholds) → RegulatoryProfile. -/
import FoodLaw.Provenance
import FoodLaw.Part113
import FoodLaw.Part114
import FoodLaw.Part117

namespace FoodLaw

structure RegulatoryProfile where
  isLowAcidFood                      : Bool
  isAcidFood                         : Bool
  isAcidifiedFoodOperational         : Bool
  isAcidifiedFoodLiteral             : Bool
  subjectToPart113                   : Bool
  subjectToPart114                   : Bool
  part117SubpartBApplies             : Bool
  part117SubpartCMicroApplies        : Bool
  part117SubpartCNonMicroApplies     : Bool  -- chemical, allergen, physical, radiological
  part117SubpartGMicroApplies        : Bool
  part117SubpartGNonMicroApplies     : Bool
  part117Sec117201Applies            : Bool
  part117Sec117201AttestationApplies : Bool
  inTomatoClassificationGap          : Bool
  activeExemptions                   : List String
  citations                          : List Citation
  advisoryFlags                      : List String
  deriving Repr, DecidableEq, Inhabited

/-- Boolean core of a profile, used by the test suite. -/
structure ProfileSummary where
  isLowAcidFood     : Bool
  isAcidFood        : Bool
  acidifiedOp       : Bool
  acidifiedLiteral  : Bool
  tomatoGap         : Bool
  part113           : Bool
  part114           : Bool
  subpartB          : Bool
  subpartCMicro     : Bool
  subpartCNonMicro  : Bool
  subpartGMicro     : Bool
  subpartGNonMicro  : Bool
  sec117201         : Bool
  sec117201Attest   : Bool
  openTexturedFlag  : Bool
  deriving Repr, DecidableEq, Inhabited

namespace Advisory
def part114NoExemption : String :=
  "Part 114 compliance grants NO § 117.5 exemption from Part 117 Subparts C and G (unlike Part 113 microbiological hazards under § 117.5(d))."
def openTextured : String :=
  "Outcome relies on the open-textured § 114.3(b) exclusion (\"small amounts of low-acid food(s)\" with a finished pH that \"does not significantly differ\"); this was supplied as an evidence flag, not computed."
def tomatoGap : String :=
  "Tomato product with finished pH between 4.60 and 4.70: neither an acid food (§ 114.3(a)) nor a low-acid food (§ 113.3(n)). Confirm the process with a process authority."
def refrigeratedLowAcid : String :=
  "Low-acid, thermally processed, sealed product held refrigerated through storage, distribution and retail: treated as outside Part 113 (commercial sterility, § 113.3(e), is defined for nonrefrigerated conditions)."
def k2Drying : String :=
  "§ 117.5(k)(2): Subpart B applies only to the packaging, packing and holding of the dried produce commodities."
def thresholds : String :=
  "Dollar cutoffs were supplied by the caller. Verify current FDA inflation-adjusted values (§ 117.3; § 117.201(a)(1) baseline year 2011)."
end Advisory

def nonMicroApplies (p : Product) (f : Facility) (t : CalendarThresholds) : Bool :=
  HazardClass.nonMicro.any (subpartCAndGApplies p f t)

def activeExemptionsOf (p : Product) (f : Facility) (t : CalendarThresholds) : List String :=
  (if subpartBExempt117_5k f then ["§ 117.5(k)(1): Subpart B does not apply"] else []) ++
  (if subpartCGInScope f then
    (if qualifiedExemption117_5a f t then ["§ 117.5(a): qualified facility, Subparts C and G do not apply"] else []) ++
    (if f.inComplianceWithPart123 then ["§ 117.5(b): Part 123 seafood HACCP activities"] else []) ++
    (if f.inComplianceWithPart120 then ["§ 117.5(c): Part 120 juice HACCP activities"] else []) ++
    (if part113Exemption117_5d p f .microbiological then ["§ 117.5(d): Part 113 activities, microbiological hazards only"] else []) ++
    (if f.inComplianceWithPart111And761 then ["§ 117.5(e): dietary supplements in compliance with Part 111 and FD&C Act § 761"] else []) ++
    (if f.subjectToProduceSafety419 then ["§ 117.5(f): activities subject to FD&C Act § 419 (produce safety)"] else []) ++
    (if f.alcoholFacilityTTBAnd415 then ["§ 117.5(i): alcoholic beverages at a TTB-permitted facility"] else []) ++
    (if f.solelyRawAgNonProduceStorage then ["§ 117.5(j): solely storing non-produce raw agricultural commodities"] else [])
  else if farmActivity f then ["Farm activity (§ 1.227): outside Subparts C and G"]
  else ["Not required to register under FD&C Act § 415: outside Subparts C and G"])

def advisoryFlagsOf (p : Product) (f : Facility) (_t : CalendarThresholds) : List String :=
  (if isAcidifiedOperational p && subpartCGInScope f then [Advisory.part114NoExemption] else []) ++
  (if reliesOnOpenTexturedExclusion p then [Advisory.openTextured] else []) ++
  (if inTomatoClassificationGap p then [Advisory.tomatoGap] else []) ++
  (if isLowAcidFood p && p.thermallyProcessed && p.hermeticallySealed && !isShelfStableNonRefrig p
    then [Advisory.refrigeratedLowAcid] else []) ++
  (if f.farmDryingProduce112 then [Advisory.k2Drying] else []) ++
  [Advisory.thresholds]

def citationsOf (p : Product) (f : Facility) (t : CalendarThresholds) : List Citation :=
  [Cite.c113_3n, Cite.c114_3a, Cite.c114_3b, Cite.c114_3d] ++
  (if !isShelfStableNonRefrig p then [Cite.c113_3e] else []) ++
  [Cite.c117_3] ++
  (if subpartBExempt117_5k f || f.farmDryingProduce112 then [Cite.c117_5k] else []) ++
  (if subpartCGInScope f then
    (if qualifiedExemption117_5a f t then [Cite.c117_5a, Cite.c117_201] else []) ++
    (if f.inComplianceWithPart123 then [Cite.c117_5b] else []) ++
    (if f.inComplianceWithPart120 then [Cite.c117_5c] else []) ++
    (if subjectToPart113 p then [Cite.c117_5d] else []) ++
    (if f.inComplianceWithPart111And761 then [Cite.c117_5e] else []) ++
    (if f.subjectToProduceSafety419 then [Cite.c117_5f] else []) ++
    (if f.alcoholFacilityTTBAnd415 then [Cite.c117_5i] else []) ++
    (if f.solelyRawAgNonProduceStorage then [Cite.c117_5j] else [])
  else [])

def classify (p : Product) (f : Facility) (t : CalendarThresholds) : RegulatoryProfile :=
  { isLowAcidFood                      := isLowAcidFood p
    isAcidFood                         := isAcidFood p
    isAcidifiedFoodOperational         := isAcidifiedOperational p
    isAcidifiedFoodLiteral             := isAcidifiedLiteral p
    subjectToPart113                   := subjectToPart113 p
    subjectToPart114                   := subjectToPart114 p
    part117SubpartBApplies             := subpartBApplies f
    part117SubpartCMicroApplies        := subpartCAndGApplies p f t .microbiological
    part117SubpartCNonMicroApplies     := nonMicroApplies p f t
    part117SubpartGMicroApplies        := subpartCAndGApplies p f t .microbiological
    part117SubpartGNonMicroApplies     := nonMicroApplies p f t
    part117Sec117201Applies            := sec117201Applies f t
    part117Sec117201AttestationApplies := sec117201AttestationApplies f t
    inTomatoClassificationGap          := inTomatoClassificationGap p
    activeExemptions                   := activeExemptionsOf p f t
    citations                          := citationsOf p f t
    advisoryFlags                      := advisoryFlagsOf p f t }

/-- Boolean summary computed directly from the decision functions (no strings), so the
    kernel can check test cases cheaply. `classify_summary_agrees` ties it to `classify`. -/
def summarize (p : Product) (f : Facility) (t : CalendarThresholds) : ProfileSummary :=
  { isLowAcidFood    := isLowAcidFood p
    isAcidFood       := isAcidFood p
    acidifiedOp      := isAcidifiedOperational p
    acidifiedLiteral := isAcidifiedLiteral p
    tomatoGap        := inTomatoClassificationGap p
    part113          := subjectToPart113 p
    part114          := subjectToPart114 p
    subpartB         := subpartBApplies f
    subpartCMicro    := subpartCAndGApplies p f t .microbiological
    subpartCNonMicro := nonMicroApplies p f t
    subpartGMicro    := subpartCAndGApplies p f t .microbiological
    subpartGNonMicro := nonMicroApplies p f t
    sec117201        := sec117201Applies f t
    sec117201Attest  := sec117201AttestationApplies f t
    openTexturedFlag := reliesOnOpenTexturedExclusion p }

def RegulatoryProfile.summary (r : RegulatoryProfile) : ProfileSummary :=
  { isLowAcidFood    := r.isLowAcidFood
    isAcidFood       := r.isAcidFood
    acidifiedOp      := r.isAcidifiedFoodOperational
    acidifiedLiteral := r.isAcidifiedFoodLiteral
    tomatoGap        := r.inTomatoClassificationGap
    part113          := r.subjectToPart113
    part114          := r.subjectToPart114
    subpartB         := r.part117SubpartBApplies
    subpartCMicro    := r.part117SubpartCMicroApplies
    subpartCNonMicro := r.part117SubpartCNonMicroApplies
    subpartGMicro    := r.part117SubpartGMicroApplies
    subpartGNonMicro := r.part117SubpartGNonMicroApplies
    sec117201        := r.part117Sec117201Applies
    sec117201Attest  := r.part117Sec117201AttestationApplies
    openTexturedFlag := r.advisoryFlags.contains Advisory.openTextured }

end FoodLaw
