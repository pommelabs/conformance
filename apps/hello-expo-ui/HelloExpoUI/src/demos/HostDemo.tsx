import { Column, Host, Text } from '@expo/ui';
import { useState } from 'react';
import { ScrollView } from 'react-native';

import { muted, useInk } from './ink';

// Host bridges React Native layout and the native view tree. Each block here
// is a separate Host with different props.
export default function HostDemo() {
  const ink = useInk();
  const [size, setSize] = useState('');
  return (
    <ScrollView contentContainerStyle={{ padding: 16, gap: 16 }}>
      <Host matchContents>
        <Text textStyle={ink}>matchContents: sized to this text</Text>
      </Host>
      <Host matchContents={{ vertical: true }} style={{ width: '100%' }}>
        <Text textStyle={ink}>matchContents vertical, full width</Text>
      </Host>
      <Host style={{ height: 80 }} colorScheme="dark">
        <Column style={{ backgroundColor: '#1C1C1E', padding: 12 }}>
          <Text textStyle={{ color: '#FFFFFF' }}>colorScheme="dark", fixed 80pt height</Text>
        </Column>
      </Host>
      <Host matchContents seedColor="#FF2D55">
        <Text textStyle={ink}>seedColor (Material 3 on Android)</Text>
      </Host>
      <Host matchContents layoutDirection="rightToLeft">
        <Column alignment="start">
          <Text textStyle={ink}>layoutDirection="rightToLeft"</Text>
          <Text textStyle={muted}>start alignment is on the right</Text>
        </Column>
      </Host>
      <Host
        matchContents
        useViewportSizeMeasurement
        onLayoutContent={(e) =>
          setSize(`${Math.round(e.nativeEvent.width)}×${Math.round(e.nativeEvent.height)}`)
        }>
        <Text textStyle={ink}>{`onLayoutContent: ${size || 'waiting'}`}</Text>
      </Host>
      <Host matchContents ignoreSafeArea="keyboard">
        <Text textStyle={ink}>ignoreSafeArea="keyboard"</Text>
      </Host>
    </ScrollView>
  );
}
