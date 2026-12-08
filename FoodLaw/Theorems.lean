/- Six machine-checked theorems about classification seams and exemption boundaries. -/
import FoodLaw.Classifier

namespace FoodLaw

/-- 1. Tomato seam: a tomato product can be neither an acid food (114.3(a)) nor a low-acid food (113.3(n)). -/
theorem tomato_classification_gap :
    ∃ p : Product,
      p.isTomatoProduct = true ∧
      p.aw1000 > 850 ∧
      isAcidFood p = false ∧
      isLowAcidFood p = false :=
  ⟨{ baseNaturalPH100 := 465, finishedEqPH100 := 465, aw1000 := 980,
     isAlcoholicBeverage := false, isTomatoProduct := true, isCarbonatedBeverage := false,
     isJamJellyPreserve := false, acidAdded := false, smallLowAcidWithNoSigPHShift := false,
     thermallyProcessed := true, hermeticallySealed := true, storedRefrigerated := false,
     distributedRefrigerated := false, retailedRefrigerated := false },
   by decide⟩

/-- 2. Reading 114.3(d)'s finished-pH definition literally into 114.3(b) gives the empty set,
    so "low-acid foods" in (b) must refer to the base food before acidification. -/
theorem part114_literal_definition_empty :
    ∀ p : Product, isAcidifiedLiteral p = false := by
  intro p
  unfold isAcidifiedLiteral isLowAcidFood114d
  by_cases h : p.finishedEqPH100 > 460
  · have h' : ¬ p.finishedEqPH100 ≤ 460 := by omega
    simp [h']
  · simp [h]

/-- 3. Part 113 compliance exempts only microbiological hazards (117.5(d)(2)). -/
theorem part113_exemption_micro_only
    (p : Product) (f : Facility) (t : CalendarThresholds)
    (hScope : subpartCGInScope f = true)
    (h113 : subjectToPart113 p = true)
    (hComp : f.inComplianceWithPart113 = true)
    (hOther : otherCGExemptions f t = false) :
    subpartCAndGApplies p f t .microbiological = false ∧
    ∀ h : HazardClass, h ≠ .microbiological → subpartCAndGApplies p f t h = true := by
  refine ⟨?_, ?_⟩
  · simp [subpartCAndGApplies, subpartCAndGExempt, part113Exemption117_5d,
      HazardClass.isMicro, hScope, h113, hComp, hOther]
  · intro h hne
    cases h <;> simp_all [subpartCAndGApplies, subpartCAndGExempt, part113Exemption117_5d,
      HazardClass.isMicro]

/-- 4. Part 114 compliance never changes Subpart C or G applicability, for any product,
    facility, thresholds or hazard class. -/
theorem part114_grants_no_part117_exemption :
    ∀ (p : Product) (f : Facility) (t : CalendarThresholds) (h : HazardClass),
      subpartCAndGApplies p { f with inComplianceWithPart114 := true } t h =
      subpartCAndGApplies p { f with inComplianceWithPart114 := false } t h := by
  intro p f t h
  rfl

/-- 5. The 114.3(b) refrigeration exclusion needs all three stages: breaking any one link
    of the cold chain leaves an otherwise acidified food in Part 114. -/
theorem part114_refrigeration_chain_strict
    (p : Product)
    (hBase : baseIsLowAcid p = true)
    (hAcid : p.acidAdded = true)
    (hAw : p.aw1000 > 850)
    (hPH : p.finishedEqPH100 ≤ 460)
    (hCarb : p.isCarbonatedBeverage = false)
    (hJam : p.isJamJellyPreserve = false)
    (hSmall : p.smallLowAcidWithNoSigPHShift = false)
    (hBreak : p.storedRefrigerated = false ∨ p.distributedRefrigerated = false ∨
              p.retailedRefrigerated = false) :
    isAcidifiedOperational p = true := by
  unfold isAcidifiedOperational acidifiedExclusionsClear
  rcases hBreak with hb | hb | hb <;> simp [hBase, hAcid, hAw, hPH, hCarb, hJam, hSmall, hb]

/-- 6. A registered, non-farm qualified facility making an acidified food is exempt from
    Subparts C and G for every hazard class, but keeps Subpart B, § 117.201 (with its
    attestations) and Part 114. -/
theorem qualified_facility_retains_cgmp_and_part114
    (p : Product) (f : Facility) (t : CalendarThresholds)
    (hReg : f.requiredToRegisterSec415 = true)
    (hNotFarm : farmActivity f = false)
    (hNoK : subpartBExempt117_5k f = false)
    (hQual : isQualifiedFacility f t = true)
    (hNotWithdrawn : f.qualifiedExemptionWithdrawnSubpartE = false)
    (hAcidified : isAcidifiedOperational p = true) :
    (∀ h : HazardClass, subpartCAndGApplies p f t h = false) ∧
    subpartBApplies f = true ∧
    sec117201Applies f t = true ∧
    sec117201AttestationApplies f t = true ∧
    subjectToPart114 p = true := by
  have hScope : subpartCGInScope f = true := by simp [subpartCGInScope, hReg, hNotFarm]
  have hA : qualifiedExemption117_5a f t = true := by
    simp [qualifiedExemption117_5a, hQual, hNotWithdrawn]
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · intro h
    simp [subpartCAndGApplies, subpartCAndGExempt, otherCGExemptions, hA]
  · simp [subpartBApplies, hNoK]
  · simp [sec117201Applies, hScope, hA]
  · simp [sec117201AttestationApplies, sec117201Applies, hScope, hA]
  · simpa [subjectToPart114] using hAcidified

private theorem advisory_contains_openTextured (b1 b2 b3 b4 b5 : Bool) :
    ((if b1 then [Advisory.part114NoExemption] else []) ++
     (if b2 then [Advisory.openTextured] else []) ++
     (if b3 then [Advisory.tomatoGap] else []) ++
     (if b4 then [Advisory.refrigeratedLowAcid] else []) ++
     (if b5 then [Advisory.k2Drying] else []) ++
     [Advisory.thresholds]).contains Advisory.openTextured = b2 := by
  have h1 : Advisory.openTextured ≠ Advisory.part114NoExemption := by
    intro h; have := congrArg (fun s => s.toList.head?) h; simp [Advisory.openTextured, Advisory.part114NoExemption] at this
  have h3 : Advisory.openTextured ≠ Advisory.tomatoGap := by
    intro h; have := congrArg (fun s => s.toList.head?) h; simp [Advisory.openTextured, Advisory.tomatoGap] at this
  have h4 : Advisory.openTextured ≠ Advisory.refrigeratedLowAcid := by
    intro h; have := congrArg (fun s => s.toList.head?) h; simp [Advisory.openTextured, Advisory.refrigeratedLowAcid] at this
  have h5 : Advisory.openTextured ≠ Advisory.k2Drying := by
    intro h; have := congrArg (fun s => s.toList.head?) h; simp [Advisory.openTextured, Advisory.k2Drying] at this
  have h6 : Advisory.openTextured ≠ Advisory.thresholds := by
    intro h; have := congrArg (fun s => s.toList.head?) h; simp [Advisory.openTextured, Advisory.thresholds] at this
  cases b1 <;> cases b2 <;> cases b3 <;> cases b4 <;> cases b5 <;> simp [h1, h3, h4, h5, h6]

/-- The Boolean summary used by the test suite agrees with `classify` on every field,
    including `openTexturedFlag`. -/
theorem classify_summary_agrees (p : Product) (f : Facility) (t : CalendarThresholds) :
    (classify p f t).summary = summarize p f t := by
  unfold classify RegulatoryProfile.summary summarize advisoryFlagsOf
  dsimp only
  rw [advisory_contains_openTextured]

end FoodLaw
