# @expo/ui `TextInput`: `onChangeText` misses the last change when typing fast (iOS)

Reproduction for [expo/expo#55435](https://github.com/expo/expo/issues/55435).

When letters are typed quickly into an `@expo/ui` `TextInput`, the last one or two now and then never reach
`onChangeText`, and they never arrive later. The field shows them and `useNativeState().get()` returns them.
Reproduced on 12/13/26 on the iOS 27.1 and iOS 26.5 simulators with a development build and the hardware keyboard.

## Versions

| | |
| --- | --- |
| expo | 58.1.3 |
| @expo/ui | 58.1.2 |
| react-native-worklets | 0.13.0 (added for the worklet modes) |
| expo-modules-core | 58.2.2 |
| react-native | 0.88.2 |
| react | 19.3.0 |
| Xcode | 27.2 (27B52) on macOS 27.2 |
| Simulators | iPhone Duo, iOS 27.1 · iPhone 17 Pro, iOS 26.5 |

Full list in [media/versions.txt](media/versions.txt).

## Run it

```sh
npm install
npx expo run:ios
```

Tap the field, type 20 letters as fast as you can on the Mac keyboard, wait about 3 s, then press **Compare**.
Keep typing and comparing. **Clear** empties the field and forgets the runs.

The scripted version used for the numbers below (DeviceHub must be frontmost, coordinates are device points):

```sh
swiftc -O tools/simkey.swift -o tools/simkey
swiftc -O tools/simtouch.swift -o tools/simtouch
UDID=<udid> X0=<mac x of device 0> Y0=<mac y of device 0> SC=<mac pt per device pt> \
  tools/typeruns.sh out 30 5 <field x> <field y> <compare x> <compare y>
```

It types 20 random letters per run with a fixed delay per key, waits 3 s, screenshots, presses Compare and
screenshots again.

## What the screen shows

- `onChangeText: N calls · last M chars`, followed by the last value `onChangeText` delivered.
- `runs R · mismatches K`: Compare reads the field with `text.get()` and compares it with the last delivered value.
- One row per run: `same` in green, or `DIFFERENT: field 100, onChangeText 99 · missing "h"` in red.

The app is [App.tsx](App.tsx). `TextInput` gets `value={useNativeState('')}`, `autoCapitalize="none"`,
`autoCorrect={false}` and `onChangeText`, inside `FieldGroup.Section` in a `Host`, like the reporter's example.

## Results

20 random letters per run, hardware keyboard, Compare 3 s after the last key.

| Device | Delay per key | Runs | Runs with letters missing |
| --- | --- | ---: | ---: |
| iPhone Duo, iOS 27.1 | 40 ms | 17 | 0 |
| iPhone Duo, iOS 27.1 | 30–200 ms random | 15 | 0 |
| iPhone Duo, iOS 27.1 | 15 ms | 15 | 0 |
| iPhone Duo, iOS 27.1 | 5 ms | 45 | 16 |
| iPhone Duo, iOS 27.1 | 2 ms | 11 | 0 |
| iPhone 17 Pro, iOS 26.5 | 40 ms | 17 | 0 |
| iPhone 17 Pro, iOS 26.5 | 15 ms | 15 | 0 |
| iPhone 17 Pro, iOS 26.5 | 5 ms | 45 | 0 |
| iPhone 17 Pro, iOS 26.5 | 2 ms | 15 | 5 |
| iPhone 17 Pro, iOS 26.5, Expo Go 58.0.9 | 40 ms | 15 | 0 |
| iPhone Duo, iOS 27.1, Expo Go 58.0.9, reporter's app | 5 ms | 30 | 8 |

- In every failing run the field had the letters and `onChangeText` lacked the last 1 to 3 of them, for example
  run 1 on iOS 27.1: field 20, `onChangeText` 17, missing `gqp`; run 5: field 100, `onChangeText` 99, missing `h`.
- The missing letters never arrive: the `typed` screenshot is taken 3 s after the last key and already shows the
  short value, and it is unchanged when Compare is pressed. The next run's keys deliver the whole text again.
- When keys come fast, `onChangeText` is called fewer times than letters typed (67 calls for 100 letters on iOS 27.1
  at 5 ms per key, 464 calls for 640 letters on iOS 26.5 at 2 ms), so SwiftUI is coalescing changes.
- At the speed a hand types (40 ms and slower) no run failed here. The reporter saw it at typing speed on iOS 27.2.
- The reporter's own app ([vianneymougang/expo-ui-textinput-lost-change](https://github.com/vianneymougang/expo-ui-textinput-lost-change))
  fails the same way in Expo Go 58.0.9 on iOS 27.1: 8 of 30 runs, for example `DIFFERENT: field has 80, onChangeText gave 79`.

## Media

iOS 27.1, iPhone Duo (`media/ios27/`)

- [run-05-missing-letter.gif](media/ios27/run-05-missing-letter.gif): run 5 typed, 3 s wait, Compare shows
  `DIFFERENT: field 100, onChangeText 99 · missing "h"`.
- [run-05-typed-vs-compared.png](media/ios27/run-05-typed-vs-compared.png): the two screenshots of run 5 side by side.
- [recording.mp4](media/ios27/recording.mp4): all 45 runs (4 min 17 s).
- Screenshots `NN-typed.png` and `NN-compared.png` for runs 1, 5, 9, 12, 30 and 45, [tap-log.txt](media/ios27/tap-log.txt).

iOS 26.5, iPhone 17 Pro (`media/ios26/`)

- [run-32-missing-letters.gif](media/ios26/run-32-missing-letters.gif): run 32, `field 640, onChangeText 638 · missing "xc"`.
- [run-32-typed-vs-compared.png](media/ios26/run-32-typed-vs-compared.png)
- [recording.mp4](media/ios26/recording.mp4): all 45 runs (4 min 13 s).
- Screenshots for runs 30, 32, 38 and 45, [tap-log.txt](media/ios26/tap-log.txt).

Reporter's app in Expo Go, iOS 27.1 (`media/reporter-app-expo-go/`): screenshots after Compare for runs 4, 15 and 30 and
[tap-log.txt](media/reporter-app-expo-go/tap-log.txt) with every run's result.

![run 5 on iOS 27.1](media/ios27/run-05-typed-vs-compared.png)

## Likely cause

Matches the reporter's reading of `@expo/ui/ios/TextFieldView.swift`. `StatefulSelectableTextField` (iOS 18+) and
`StatefulTextField` set `userMutatingState = true` in the text binding's setter and reset it to `false` in the first
`onChange(of: state.value)` that passes the guard, right before calling `onTextChange`. When SwiftUI runs the setter
twice before it delivers the first `onChange`, the second `onChange` finds the flag `false` and returns, so the
newest value is never sent. The device log shows SwiftUI complaining about exactly this during a failing run:

```
[com.apple.SwiftUI:Invalid Configuration] onChange(of: Optional<String>) action tried to update multiple times per frame.
```

The field itself and the `ObservableState` keep the right text, which is why `text.get()` is correct.

## Fix

Fix PR: [expo/expo#55439](https://github.com/expo/expo/pull/55439) (branch `fix/expo-ui-ios-text-field-fast-typing` on [dileepapeiris/expo](https://github.com/dileepapeiris/expo)).
The same change for `@expo/ui` 58.1.2 is in
[patches/expo-ui-58.1.2-ios-text-field-fast-typing.patch](patches/expo-ui-58.1.2-ios-text-field-fast-typing.patch), the
upstream version in [patches/expo-ui-upstream-ios-text-field-fast-typing.patch](patches/expo-ui-upstream-ios-text-field-fast-typing.patch).

The text binding's setter now reports the edit itself, as `SearchableModifier` already does, instead of setting a
flag that `onChange` reset once per frame. `lastTypedText` replaces the flag: `onChange` compares against it (to cut
typed text at `maxLength` and to reset the selection when JS replaces the text) and never resets it, so two edits in
one frame no longer lose the second one. `SecureField` gets the same change.

After the first review the worklet callback (`onTextChangeSync`, used when `onTextChange` is a `'worklet'`) went back
to `onChange`, run only for the last typed text and after the `maxLength` cut. A worklet that writes a different text
back (a digit filter, a phone mask) needs the field to render the typed text first, otherwise the field keeps showing
what was typed while the state holds the filtered text. The JS event stays in the setter.

After the second review `lastTypedText` is cleared right before the worklet runs, so a later JS write that happens to
equal the last typed text is not taken for typing: the worklet does not run for it and the selectable field still
drops its selection.

### Trying the patch

```sh
cd node_modules/@expo/ui && patch -p1 < ../../../patches/expo-ui-58.1.2-ios-text-field-fast-typing.patch && cd -
npx expo run:ios
```

### Before and after

Same script, same simulators, 30 runs at 5 ms per key then 15 runs at 2 ms.

| Device | Runs | Before: runs with letters missing | After |
| --- | ---: | ---: | ---: |
| iPhone Duo, iOS 27.1 | 45 | 15 | 0 |
| iPhone 17 Pro, iOS 26.5 | 45 | 5 | 0 |

With the fix `onChangeText` is called once per letter even at 5 ms per key (899 calls for 899 letters). `maxLength={10}`
still cuts 15 typed letters to 10 in the field and in `onChangeText`, and typing after **Clear** (a JS `text.set('')`)
still works.

![run 5 before and after](media/after-fix/ios27/before-vs-after-run-05.png)

After-fix media: [media/after-fix/ios27](media/after-fix/ios27) (recording, run 5 GIF, screenshots, tap log),
[media/after-fix/ios26](media/after-fix/ios26) (recording, run 32 before/after, tap log),
[media/after-fix/maxlength](media/after-fix/maxlength).

### After the review change

The app now has five modes: `text` (the universal `TextInput`), `secure` (`SecureField`), `filter` (a `'worklet'`
`onTextChange` that keeps digits only), `mask` (a `'worklet'` phone mask) and `max` (`maxLength={10}`).
`react-native-worklets` is installed for the worklet modes. `tools/batch.sh` runs all of it; `tools/cases.sh` types
one text at normal speed. Every typing step first checks that DeviceHub is frontmost and aborts otherwise.

| Field | Device | Runs (5 ms, then 2 ms per key) | Runs with letters missing |
| --- | --- | ---: | ---: |
| `TextField`, iOS 18+ selectable path | iPhone Duo, iOS 27.1 | 45 | 0 |
| `SecureField` | iPhone Duo, iOS 27.1 | 45 | 0 |
| `TextField`, iOS 18+ selectable path | iPhone 17 Pro, iOS 26.5 | 45 | 0 |
| `SecureField` | iPhone 17 Pro, iOS 26.5 | 45 | 0 |
| `TextField`, iOS 17 path (`#available` forced to the `else` branch) | iPhone Duo, iOS 27.1 | 45 | 0 |

Worklets at 60 ms per key, all three builds:

| Case | Typed | Field and state |
| --- | --- | --- |
| Digit filter | `1a2b3` | `123` |
| Phone mask, 11th digit | `55512345678` | `(555) 123-4567` |
| Phone mask after **Clear** | `2125550199` | `(212) 555-0199` |
| `maxLength={10}` | 15 letters | 10 letters |

At 5 ms per key the filter worklet can still miss an edit when two land in one frame (the `onChange` per-frame limit,
unchanged by the fix), so a few letters stay in the field that the worklet never saw. The JS event path has no such
limit.

![text, secure, filter, mask and maxLength after the change, iOS 27.1](media/review-1/ios27/overview.png)

Media: [media/review-1/ios27](media/review-1/ios27), [media/review-1/ios26](media/review-1/ios26),
[media/review-1/ios27-ios17-path](media/review-1/ios27-ios17-path) (screenshots, recordings, tap logs, console logs
with every worklet call, device log line proving the iOS 17 path).

### After the second review change

Two more modes: `jsw` (`TextField` with a worklet that only logs) and `jsws` (the same on `SecureField`), plus two
buttons that write from JS: **JS set ''** and **JS set abc**. `tools/jscase.sh` types `abc` at 60 ms, presses both
buttons, then Compare. The worklet must run for `a`, `ab`, `abc` and never for the two JS writes.

| Field | Device | JS-write runs | Worklet calls after a JS write |
| --- | --- | ---: | ---: |
| `TextField`, iOS 18+ selectable path | iPhone Duo, iOS 27.1 | 3 | 0 |
| `SecureField` | iPhone Duo, iOS 27.1 | 3 | 0 |
| `TextField`, iOS 18+ selectable path | iPhone 17 Pro, iOS 26.5 | 6 | 0 |
| `SecureField` | iPhone 17 Pro, iOS 26.5 | 3 | 0 |
| `TextField`, iOS 17 path (forced) | iPhone Duo, iOS 27.1 | 3 | 0 |
| `SecureField` (iOS 17 path build) | iPhone Duo, iOS 27.1 | 3 | 0 |

Fast typing and the worklet cases were run again on the same builds: text and secure 45 runs each with 0 lost letters
on both devices, text 45 runs with 0 lost letters on the iOS 17 path, and the filter, mask and `maxLength` cases
unchanged.

Media: [media/review-2/ios27](media/review-2/ios27), [media/review-2/ios26](media/review-2/ios26),
[media/review-2/ios27-ios17-path](media/review-2/ios27-ios17-path).

## Workaround

Read the field with `useNativeState().get()` when the value is needed (on submit, in the request) instead of the
last value `onChangeText` delivered.
