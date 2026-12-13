import { Button, FieldGroup, Host, TextInput, useNativeState } from '@expo/ui';
import { useRef, useState } from 'react';
import { ScrollView, StyleSheet, Text, View } from 'react-native';

type Run = { n: number; inField: string; delivered: string };

export default function App() {
  const text = useNativeState('');
