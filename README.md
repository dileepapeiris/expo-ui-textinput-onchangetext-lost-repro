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
