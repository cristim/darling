import Foundation
import HealthKit

// Prints numbers, booleans and whether something equals our own guess. Never a text that comes from the system.
setvbuf(stdout, nil, _IONBF, 0)
typealias Mind = HKStateOfMind
func code(_ e: Error?) -> String { guard let e = e as NSError? else { return "none" }; return "\(e.code) domain guess \(e.domain == "com.apple.healthkit") HKError \(e is HKError) info \(e.userInfo.count)" }
func first(_ s: String, _ g: [String]) -> String { "guess \(g.firstIndex(of: s) ?? -1) length \(s.count)" }
let day = Date(timeIntervalSinceReferenceDate: 1000), later = Date(timeIntervalSinceReferenceDate: 1600)
let mindful = HKObjectType.categoryType(forIdentifier: .mindfulSession)!

func numbers() {
    print("label amazed", Mind.Label.amazed.rawValue)
    print("label amused", Mind.Label.amused.rawValue)
    print("label angry", Mind.Label.angry.rawValue)
    print("label annoyed", Mind.Label.annoyed.rawValue)
    print("label anxious", Mind.Label.anxious.rawValue)
    print("label ashamed", Mind.Label.ashamed.rawValue)
    print("label brave", Mind.Label.brave.rawValue)
    print("label calm", Mind.Label.calm.rawValue)
    print("label confident", Mind.Label.confident.rawValue)
    print("label content", Mind.Label.content.rawValue)
    print("label disappointed", Mind.Label.disappointed.rawValue)
    print("label discouraged", Mind.Label.discouraged.rawValue)
    print("label disgusted", Mind.Label.disgusted.rawValue)
    print("label drained", Mind.Label.drained.rawValue)
    print("label embarrassed", Mind.Label.embarrassed.rawValue)
    print("label excited", Mind.Label.excited.rawValue)
    print("label frustrated", Mind.Label.frustrated.rawValue)
    print("label grateful", Mind.Label.grateful.rawValue)
    print("label guilty", Mind.Label.guilty.rawValue)
    print("label happy", Mind.Label.happy.rawValue)
    print("label hopeful", Mind.Label.hopeful.rawValue)
    print("label hopeless", Mind.Label.hopeless.rawValue)
    print("label indifferent", Mind.Label.indifferent.rawValue)
    print("label irritated", Mind.Label.irritated.rawValue)
    print("label jealous", Mind.Label.jealous.rawValue)
    print("label joyful", Mind.Label.joyful.rawValue)
    print("label lonely", Mind.Label.lonely.rawValue)
    print("label overwhelmed", Mind.Label.overwhelmed.rawValue)
    print("label passionate", Mind.Label.passionate.rawValue)
    print("label peaceful", Mind.Label.peaceful.rawValue)
    print("label proud", Mind.Label.proud.rawValue)
    print("label relieved", Mind.Label.relieved.rawValue)
    print("label sad", Mind.Label.sad.rawValue)
    print("label satisfied", Mind.Label.satisfied.rawValue)
    print("label scared", Mind.Label.scared.rawValue)
    print("label stressed", Mind.Label.stressed.rawValue)
    print("label surprised", Mind.Label.surprised.rawValue)
    print("label worried", Mind.Label.worried.rawValue)
    print("association community", Mind.Association.community.rawValue)
    print("association currentEvents", Mind.Association.currentEvents.rawValue)
    print("association dating", Mind.Association.dating.rawValue)
    print("association education", Mind.Association.education.rawValue)
    print("association family", Mind.Association.family.rawValue)
    print("association fitness", Mind.Association.fitness.rawValue)
    print("association friends", Mind.Association.friends.rawValue)
    print("association health", Mind.Association.health.rawValue)
    print("association hobbies", Mind.Association.hobbies.rawValue)
    print("association identity", Mind.Association.identity.rawValue)
    print("association money", Mind.Association.money.rawValue)
    print("association partner", Mind.Association.partner.rawValue)
    print("association selfCare", Mind.Association.selfCare.rawValue)
    print("association spirituality", Mind.Association.spirituality.rawValue)
    print("association tasks", Mind.Association.tasks.rawValue)
    print("association travel", Mind.Association.travel.rawValue)
    print("association weather", Mind.Association.weather.rawValue)
    print("association work", Mind.Association.work.rawValue)
    print("valence neutral", Mind.ValenceClassification.neutral.rawValue)
    print("valence pleasant", Mind.ValenceClassification.pleasant.rawValue)
    print("valence slightlyPleasant", Mind.ValenceClassification.slightlyPleasant.rawValue)
    print("valence slightlyUnpleasant", Mind.ValenceClassification.slightlyUnpleasant.rawValue)
    print("valence unpleasant", Mind.ValenceClassification.unpleasant.rawValue)
    print("valence veryPleasant", Mind.ValenceClassification.veryPleasant.rawValue)
    print("valence veryUnpleasant", Mind.ValenceClassification.veryUnpleasant.rawValue)
    print("error errorAnotherWorkoutSessionStarted", HKError.Code.errorAnotherWorkoutSessionStarted.rawValue)
    print("error errorAuthorizationDenied", HKError.Code.errorAuthorizationDenied.rawValue)
    print("error errorAuthorizationNotDetermined", HKError.Code.errorAuthorizationNotDetermined.rawValue)
    print("error errorBackgroundWorkoutSessionNotAllowed", HKError.Code.errorBackgroundWorkoutSessionNotAllowed.rawValue)
    print("error errorDatabaseInaccessible", HKError.Code.errorDatabaseInaccessible.rawValue)
    print("error errorDataSizeExceeded", HKError.Code.errorDataSizeExceeded.rawValue)
    print("error errorHealthDataRestricted", HKError.Code.errorHealthDataRestricted.rawValue)
    print("error errorHealthDataUnavailable", HKError.Code.errorHealthDataUnavailable.rawValue)
    print("error errorInvalidArgument", HKError.Code.errorInvalidArgument.rawValue)
    print("error errorNoData", HKError.Code.errorNoData.rawValue)
    print("error errorNotPermissibleForGuestUserMode", HKError.Code.errorNotPermissibleForGuestUserMode.rawValue)
    print("error errorRequiredAuthorizationDenied", HKError.Code.errorRequiredAuthorizationDenied.rawValue)
    print("error errorUserCanceled", HKError.Code.errorUserCanceled.rawValue)
    print("error errorUserExitedWorkoutSession", HKError.Code.errorUserExitedWorkoutSession.rawValue)
    print("error errorWorkoutActivityNotAllowed", HKError.Code.errorWorkoutActivityNotAllowed.rawValue)
    print("error unknownError", HKError.Code.unknownError.rawValue)
    print("error none", HKError.noError.rawValue)
    for (n, i) in [
        ("appleStandHour", HKCategoryTypeIdentifier.appleStandHour),
        ("appleWalkingSteadinessEvent", HKCategoryTypeIdentifier.appleWalkingSteadinessEvent),
        ("audioExposureEvent", HKCategoryTypeIdentifier.audioExposureEvent),
        ("cervicalMucusQuality", HKCategoryTypeIdentifier.cervicalMucusQuality),
        ("contraceptive", HKCategoryTypeIdentifier.contraceptive),
        ("environmentalAudioExposureEvent", HKCategoryTypeIdentifier.environmentalAudioExposureEvent),
        ("handwashingEvent", HKCategoryTypeIdentifier.handwashingEvent),
        ("headphoneAudioExposureEvent", HKCategoryTypeIdentifier.headphoneAudioExposureEvent),
        ("highHeartRateEvent", HKCategoryTypeIdentifier.highHeartRateEvent),
        ("hypertensionEvent", HKCategoryTypeIdentifier.hypertensionEvent),
        ("infrequentMenstrualCycles", HKCategoryTypeIdentifier.infrequentMenstrualCycles),
        ("intermenstrualBleeding", HKCategoryTypeIdentifier.intermenstrualBleeding),
        ("irregularHeartRhythmEvent", HKCategoryTypeIdentifier.irregularHeartRhythmEvent),
        ("irregularMenstrualCycles", HKCategoryTypeIdentifier.irregularMenstrualCycles),
        ("lactation", HKCategoryTypeIdentifier.lactation),
        ("lowCardioFitnessEvent", HKCategoryTypeIdentifier.lowCardioFitnessEvent),
        ("lowHeartRateEvent", HKCategoryTypeIdentifier.lowHeartRateEvent),
        ("menstrualFlow", HKCategoryTypeIdentifier.menstrualFlow),
        ("mindfulSession", HKCategoryTypeIdentifier.mindfulSession),
        ("ovulationTestResult", HKCategoryTypeIdentifier.ovulationTestResult),
        ("persistentIntermenstrualBleeding", HKCategoryTypeIdentifier.persistentIntermenstrualBleeding),
        ("pregnancy", HKCategoryTypeIdentifier.pregnancy),
        ("pregnancyTestResult", HKCategoryTypeIdentifier.pregnancyTestResult),
        ("progesteroneTestResult", HKCategoryTypeIdentifier.progesteroneTestResult),
        ("prolongedMenstrualPeriods", HKCategoryTypeIdentifier.prolongedMenstrualPeriods),
        ("sexualActivity", HKCategoryTypeIdentifier.sexualActivity),
        ("sleepAnalysis", HKCategoryTypeIdentifier.sleepAnalysis),
        ("toothbrushingEvent", HKCategoryTypeIdentifier.toothbrushingEvent),
    ] { print("identifier", n, i.rawValue.lowercased() == ("HKCategoryTypeIdentifier" + n).lowercased(), "upper", i.rawValue == "HKCategoryTypeIdentifier" + n.prefix(1).uppercased() + n.dropFirst()) }
    print("kind", Mind.Kind.momentaryEmotion.rawValue, Mind.Kind.dailyMood.rawValue)
    print("status", HKAuthorizationStatus.notDetermined.rawValue, HKAuthorizationStatus.sharingDenied.rawValue, HKAuthorizationStatus.sharingAuthorized.rawValue)
    print("request", HKAuthorizationRequestStatus.unknown.rawValue, HKAuthorizationRequestStatus.shouldRequest.rawValue, HKAuthorizationRequestStatus.unnecessary.rawValue)
}
func types() {
    let mind = HKObjectType.stateOfMindType()
    print("available", HKHealthStore.isHealthDataAvailable())
    print("same object", HKObjectType.categoryType(forIdentifier: .mindfulSession) === mindful, "equal", HKCategoryType(.mindfulSession) == mindful)
    print("class category", type(of: mindful) == HKCategoryType.self, "mind", type(of: mind) == HKStateOfMindType.self)
    print("identifier kept", mindful.identifier == HKCategoryTypeIdentifier.mindfulSession.rawValue)
    print("mind identifier", first(mind.identifier, ["HKDataTypeStateOfMind", "HKStateOfMindTypeIdentifier", "HKDataTypeIdentifierStateOfMind"]))
    print("mind same", mind === HKObjectType.stateOfMindType(), "equal", mind == HKObjectType.stateOfMindType(), "not mindful", mind != mindful)
    print("unknown nil", HKObjectType.categoryType(forIdentifier: HKCategoryTypeIdentifier(rawValue: "nosuch")) == nil)
    print("per object", mindful.requiresPerObjectAuthorization(), mind.requiresPerObjectAuthorization())
    for t in [mindful, mind] as [HKSampleType] { print("durations", t.isMinimumDurationRestricted, t.isMaximumDurationRestricted, t.minimumAllowedDuration, t.maximumAllowedDuration, t.allowsRecalibrationForEstimates) }
    print("copy same", (mindful.copy() as AnyObject) === mindful)
    let d = try? NSKeyedArchiver.archivedData(withRootObject: mindful, requiringSecureCoding: true)
    print("archive", d != nil, (try? NSKeyedUnarchiver.unarchivedObject(ofClass: HKObjectType.self, from: d ?? Data())) == mindful)
}
func samples() {
    let s = HKCategorySample(type: mindful, value: 0, start: day, end: later), t = HKCategorySample(type: mindful, value: 0, start: day, end: later)
    print("sample", s.value, s.startDate == day, s.endDate == later, s.categoryType == mindful, s.sampleType == mindful, s.hasUndeterminedDuration)
    print("metadata nil", s.metadata == nil, "device nil", s.device == nil, "uuid differs", s.uuid != t.uuid, "equal to other", s == t)
    print("kept metadata", HKCategorySample(type: mindful, value: 0, start: day, end: later, metadata: ["a": 1]).metadata?.count ?? -1, "empty", HKCategorySample(type: mindful, value: 0, start: day, end: later, metadata: [:]).metadata?.count ?? -1)
    let d = try? NSKeyedArchiver.archivedData(withRootObject: s, requiringSecureCoding: true)
    let b = try? NSKeyedUnarchiver.unarchivedObject(ofClass: HKCategorySample.self, from: d ?? Data())
    print("archive", d != nil, b?.uuid == s.uuid, b?.value ?? -1, b == s)
    let m = HKStateOfMind(date: day, kind: .dailyMood, valence: 0.5, labels: [.happy, .calm, .happy], associations: [.work, .family])
    print("mind", m.kind == .dailyMood, m.valence, m.valenceClassification.rawValue, "labels", m.labels.map(\.rawValue), "associations", m.associations.map(\.rawValue), m.startDate == day, m.endDate == day)
    print("mind metadata", m.metadata?.count ?? -1, "type", m.sampleType == HKObjectType.stateOfMindType())
    var last = 0
    for i in -100...100 { let c = HKStateOfMind(date: day, kind: .momentaryEmotion, valence: Double(i) / 100, labels: [], associations: []).valenceClassification.rawValue; if c != last { print("class", c, "from", i); last = c } }
    print("empty", HKStateOfMind(date: day, kind: .dailyMood, valence: 0, labels: [], associations: []).labels.count)
}
func store() async {
    let h = HKHealthStore()
    print("status", h.authorizationStatus(for: mindful).rawValue, "records", h.supportsHealthRecords(), "earliest", h.earliestPermittedSampleDate() == .distantPast)
    do { try await h.requestAuthorization(toShare: [mindful], read: [mindful]); print("authorized") } catch { print("authorization", code(error)) }
    let r: (Int, Error?) = await withCheckedContinuation { c in h.getRequestStatusForAuthorization(toShare: [mindful], read: []) { c.resume(returning: ($0.rawValue, $1)) } }
    print("request status", r.0, code(r.1))
    let s = HKCategorySample(type: mindful, value: 0, start: day, end: later)
    do { try await h.save(s); print("saved") } catch { print("save", code(error)) }
    do { try await h.delete(s); print("deleted") } catch { print("delete", code(error)) }
}
switch CommandLine.arguments.last {
case "numbers": numbers()
case "types": types()
case "samples": samples()
case "alias": print("environmental is audioExposure", HKCategoryTypeIdentifier.environmentalAudioExposureEvent == .audioExposureEvent)
case "long": let s = HKCategorySample(type: mindful, value: 0, start: day, end: .distantFuture); print("made", s.hasUndeterminedDuration)
case "limit": let s = HKCategorySample(type: mindful, value: 0, start: day, end: day.addingTimeInterval(2419200)); print("made", s.value)
case "overlimit": let s = HKCategorySample(type: mindful, value: 0, start: day, end: day.addingTimeInterval(2419201)); print("made", s.value)
case "wrongmetadata": let s = HKCategorySample(type: mindful, value: 0, start: day, end: later, metadata: ["a": [1]]); print("made", s.metadata?.count ?? -1)
case "sleep": let s = HKCategorySample(type: HKCategoryType(.sleepAnalysis), value: 99, start: day, end: later); print("made", s.value)
case "save": do { try await HKHealthStore().save(HKCategorySample(type: mindful, value: 0, start: day, end: later)); print("saved") } catch { print("save", code(error)) }
case "delete": do { try await HKHealthStore().delete(HKCategorySample(type: mindful, value: 0, start: day, end: later)); print("deleted") } catch { print("delete", code(error)) }
case "authorize": do { try await HKHealthStore().requestAuthorization(toShare: [mindful], read: [mindful]); print("authorized") } catch { print("authorization", code(error)) }
case "status": print("status", HKHealthStore().authorizationStatus(for: mindful).rawValue)
case "reversed": _ = HKCategorySample(type: mindful, value: 0, start: later, end: day); print("made")
case "value": _ = HKCategorySample(type: mindful, value: 7, start: day, end: later); print("made")
case "valence": let v = HKStateOfMind(date: day, kind: .dailyMood, valence: 1.5, labels: [], associations: []); print("made", v.valence)
case "emptyrequest": let e: Error? = await withCheckedContinuation { c in HKHealthStore().requestAuthorization(toShare: [], read: []) { ok, e in print("ok", ok); c.resume(returning: e) } }; print(code(e))
default: await store()
}
print("done")
