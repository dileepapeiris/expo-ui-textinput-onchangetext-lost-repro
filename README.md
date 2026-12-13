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
