import {
  Button,
  Column,
  Host,
  Row,
  ScrollView,
  Text,
  TextInput,
  useNativeState,
  type TextInputRef,
} from '@expo/ui';
import { useCallback, useRef, useState } from 'react';

import { muted, useInk } from './ink';

function formatPhone(input: string) {
  'worklet';
  const digits = input.replace(/\D/g, '').slice(0, 10);
  if (digits.length <= 3) return digits;
  if (digits.length <= 6) return `(${digits.slice(0, 3)}) ${digits.slice(3)}`;
  return `(${digits.slice(0, 3)}) ${digits.slice(3, 6)}-${digits.slice(6)}`;
}

export default function TextInputDemo() {
  const ink = useInk();
  const inputRef = useRef<TextInputRef>(null);
  const [typed, setTyped] = useState('hello');
  const [submitted, setSubmitted] = useState('');
  const [focused, setFocused] = useState(false);

  // Controlled: the value lives in native state and a worklet rewrites it on
  // the UI thread.
  const shout = useNativeState('Hello');
  const onShout = useCallback(
    (value: string) => {
      'worklet';
      shout.value = value.toUpperCase();
    },
    [shout]
  );

  const phone = useNativeState('(555) 123-4567');
  const selection = useNativeState({ start: 0, end: 0 });
  const onPhone = useCallback(
    (value: string) => {
      'worklet';
      const formatted = formatPhone(value);
      if (formatted !== value) {
        phone.value = formatted;
        selection.value = { start: formatted.length, end: formatted.length };
      }
    },
    [phone, selection]
  );

  return (
    <Host style={{ flex: 1 }}>
      <ScrollView>
        <Column spacing={12} style={{ padding: 16 }}>
        <Text textStyle={muted}>Uncontrolled, with a ref</Text>
        <TextInput
          ref={inputRef}
          defaultValue="hello"
          placeholder="Type here"
          onChangeText={setTyped}
          onSubmitEditing={setSubmitted}
          onFocus={() => setFocused(true)}
          onBlur={() => setFocused(false)}
          returnKeyType="done"
          testID="text-input"
        />
        <Row spacing={8}>
          <Button label="Focus" variant="outlined" onPress={() => inputRef.current?.focus()} />
          <Button label="Blur" variant="outlined" onPress={() => inputRef.current?.blur()} />
          <Button label="Clear" variant="outlined" onPress={() => inputRef.current?.clear()} />
        </Row>
        <Text textStyle={ink}>{`"${typed}" ${focused ? '(focused)' : ''} submitted: "${submitted}"`}</Text>

        <Text textStyle={muted}>Controlled with useNativeState and a worklet: upper-cases</Text>
        <TextInput value={shout} onChangeText={onShout} autoCapitalize="characters" />

        <Text textStyle={muted}>Phone mask (worklet, selection state)</Text>
        <TextInput
          value={phone}
          selection={selection}
          keyboardType="phone-pad"
          placeholder="(555) 123-4567"
          onChangeText={onPhone}
        />

        <Text textStyle={muted}>Secure, max 8 characters</Text>
        <TextInput secureTextEntry maxLength={8} placeholder="Password" autoComplete="password" />

        <Text textStyle={muted}>Email keyboard, no autocorrect</Text>
        <TextInput
          keyboardType="email-address"
          autoCapitalize="none"
          autoCorrect={false}
          placeholder="you@example.com"
          placeholderTextColor="#8E8E93"
          cursorColor="#FF2D55"
          selectionColor="#FF2D55"
        />

        <Text textStyle={muted}>Multiline, 3 rows, styled</Text>
        <TextInput
          multiline
          numberOfLines={3}
          defaultValue={'Line one\nLine two'}
          style={{ padding: 8, borderWidth: 1, borderColor: '#8E8E93', borderRadius: 8 }}
          textStyle={{ ...ink, fontSize: 15 }}
        />

        <Text textStyle={muted}>Read-only, centred</Text>
        <TextInput defaultValue="Can't edit this" readOnly textAlign="center" />
        </Column>
      </ScrollView>
    </Host>
  );
}
