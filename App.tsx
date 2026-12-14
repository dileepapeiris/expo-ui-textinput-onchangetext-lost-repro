import { Button, FieldGroup, Host, TextInput, useNativeState } from '@expo/ui';
import { SecureField, TextField } from '@expo/ui/swift-ui';
import { autocorrectionDisabled, textInputAutocapitalization } from '@expo/ui/swift-ui/modifiers';
import { type ComponentProps, useRef, useState } from 'react';
import { Pressable, ScrollView, StyleSheet, Text, View } from 'react-native';
import { scheduleOnRN } from 'react-native-worklets';

type Run = { n: number; inField: string; delivered: string };
type Mode = 'text' | 'secure' | 'filter' | 'mask' | 'max' | 'jsw' | 'jsws';
const MODES: Mode[] = ['text', 'secure', 'filter', 'mask', 'max', 'jsw', 'jsws'];

function phoneMask(value: string) {
  'worklet';
  const d = value.replace(/\D/g, '').slice(0, 10);
  if (d.length > 6) return `(${d.slice(0, 3)}) ${d.slice(3, 6)}-${d.slice(6)}`;
  if (d.length > 3) return `(${d.slice(0, 3)}) ${d.slice(3)}`;
  if (d.length > 0) return `(${d}`;
  return '';
}

export default function App() {
  const text = useNativeState('');
  const swiftText = text as unknown as ComponentProps<typeof TextField>['text'];
  const delivered = useRef('');
  const [mode, setMode] = useState<Mode>('text');
  const [last, setLast] = useState('');
  const [calls, setCalls] = useState(0);
  const [runs, setRuns] = useState<Run[]>([]);

  const onChangeText = (value: string) => {
    delivered.current = value;
    setLast(value);
    setCalls((n) => n + 1);
  };

  const onWorklet = (received: string, written: string) => {
    console.log(JSON.stringify({ mode, worklet: received, wrote: written }));
    onChangeText(written);
  };

  const filter = (value: string) => {
    'worklet';
    const digits = value.replace(/\D/g, '');
    if (digits !== value) text.set(digits);
    scheduleOnRN(onWorklet, value, digits);
  };

  const mask = (value: string) => {
    'worklet';
    const masked = phoneMask(value);
    if (masked !== value) text.set(masked);
    scheduleOnRN(onWorklet, value, masked);
  };

  const logOnly = (value: string) => {
    'worklet';
    scheduleOnRN(onWorklet, value, value);
  };

  const jsWrite = (value: string) => {
    console.log(JSON.stringify({ mode, jsWrite: value }));
    text.set(value);
  };

  const compare = () => {
    const inField = text.get();
    const run = { n: runs.length + 1, inField, delivered: delivered.current };
    setRuns([run, ...runs]);
    console.log(JSON.stringify({ mode, ...run }));
  };

  const clear = () => {
    text.set('');
    delivered.current = '';
    setLast('');
    setCalls(0);
    setRuns([]);
  };

  const pick = (next: Mode) => {
    clear();
    setMode(next);
  };

  const plain = [textInputAutocapitalization('never'), autocorrectionDisabled()];

  const mismatches = runs.filter((r) => r.inField !== r.delivered).length;

  return (
    <View style={styles.root}>
      <Text style={styles.title}>expo/expo#55435 · {mode}</Text>
      <View style={styles.modes}>
        {MODES.map((m) => (
          <Pressable key={m} onPress={() => pick(m)} style={[styles.mode, m === mode && styles.modeOn]}>
            <Text style={[styles.modeText, m === mode && styles.modeTextOn]}>{m}</Text>
          </Pressable>
        ))}
      </View>
      <Host key={mode} style={styles.host}>
        <FieldGroup>
          <FieldGroup.Section>
            {mode === 'text' && (
              <TextInput value={text} placeholder="Type here" autoCapitalize="none" autoCorrect={false} onChangeText={onChangeText} />
            )}
            {mode === 'secure' && <SecureField text={swiftText} placeholder="Password" onTextChange={onChangeText} />}
            {mode === 'filter' && <TextField text={swiftText} placeholder="Digits only (worklet)" modifiers={plain} onTextChange={filter} />}
            {mode === 'mask' && <TextField text={swiftText} placeholder="Phone mask (worklet)" modifiers={plain} onTextChange={mask} />}
            {mode === 'max' && (
              <TextInput value={text} placeholder="maxLength 10" maxLength={10} autoCapitalize="none" autoCorrect={false} onChangeText={onChangeText} />
            )}
            {mode === 'jsw' && <TextField text={swiftText} placeholder="Worklet logs only" modifiers={plain} onTextChange={logOnly} />}
            {mode === 'jsws' && <SecureField text={swiftText} placeholder="Secure, worklet logs only" onTextChange={logOnly} />}
            <Button label="Compare" onPress={compare} />
            <Button label="Clear" onPress={clear} />
            <Button label="JS set ''" onPress={() => jsWrite('')} />
            <Button label="JS set abc" onPress={() => jsWrite('abc')} />
          </FieldGroup.Section>
        </FieldGroup>
      </Host>
      <View style={styles.status}>
        <Text style={styles.line}>
          onTextChange: {calls} calls · last {last.length} chars
        </Text>
        <Text style={styles.mono}>{last || '(nothing yet)'}</Text>
        <Text style={styles.line}>
          runs {runs.length} · mismatches {mismatches}
        </Text>
      </View>
      <ScrollView style={styles.list}>
        {runs.map((r) => (
          <Text key={r.n} style={[styles.row, r.inField !== r.delivered && styles.bad]}>
            #{r.n} {r.inField === r.delivered ? 'same' : 'DIFFERENT'}: field "{r.inField}" ({r.inField.length}), onTextChange {r.delivered.length}
            {r.inField !== r.delivered ? ` · missing "${r.inField.slice(r.delivered.length)}"` : ''}
          </Text>
        ))}
      </ScrollView>
    </View>
  );
}

const styles = StyleSheet.create({
  root: { flex: 1, backgroundColor: '#fff', paddingTop: 64 },
  host: { height: 330 },
  title: { fontSize: 20, fontWeight: '600', marginTop: 12, marginHorizontal: 16 },
  modes: { flexDirection: 'row', gap: 6, marginHorizontal: 16, marginTop: 6, marginBottom: 4 },
  mode: { paddingHorizontal: 10, paddingVertical: 6, borderRadius: 8, backgroundColor: '#eee' },
  modeOn: { backgroundColor: '#0a7' },
  modeText: { fontSize: 14, color: '#333' },
  modeTextOn: { color: '#fff', fontWeight: '600' },
  status: { marginHorizontal: 16, marginTop: 12, gap: 4 },
  line: { fontSize: 16 },
  mono: { fontFamily: 'Menlo', fontSize: 14, color: '#333' },
  list: { flex: 1, marginTop: 12, paddingHorizontal: 16 },
  row: { fontSize: 15, paddingVertical: 4, color: '#1a7f37' },
  bad: { color: '#c00', fontWeight: '600' },
});
