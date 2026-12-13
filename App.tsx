import { Button, FieldGroup, Host, TextInput, useNativeState } from '@expo/ui';
import { useRef, useState } from 'react';
import { ScrollView, StyleSheet, Text, View } from 'react-native';

type Run = { n: number; inField: string; delivered: string };

export default function App() {
  const text = useNativeState('');
  const delivered = useRef('');
  const [last, setLast] = useState('');
  const [calls, setCalls] = useState(0);
  const [runs, setRuns] = useState<Run[]>([]);

  const onChangeText = (value: string) => {
    delivered.current = value;
    setLast(value);
    setCalls((n) => n + 1);
  };

  const compare = () => {
    const inField = text.get();
