import { Column, Host, RNHostView, Row, Text } from '@expo/ui';
import { useState } from 'react';
import { Pressable, Text as RNText, View } from 'react-native';

import { muted, useInk } from './ink';

export default function RNHostViewDemo() {
  const ink = useInk();
  const [taps, setTaps] = useState(0);
  const [layout, setLayout] = useState('');
  return (
    <Host style={{ flex: 1 }}>
      <Column spacing={20} alignment="start" style={{ padding: 16 }}>
        <Text textStyle={{ ...ink, fontWeight: 'bold' }}>Native label above React Native content</Text>
        <RNHostView
          matchContents
          onLayout={(e) =>
            setLayout(`${Math.round(e.nativeEvent.layout.width)}×${Math.round(e.nativeEvent.layout.height)}`)
          }>
          <Pressable
            onPress={() => setTaps((n) => n + 1)}
            style={{ padding: 16, backgroundColor: '#9B59B6', borderRadius: 10 }}>
            <RNText style={{ color: 'white' }}>{`React Native Pressable, tapped ${taps} times`}</RNText>
          </Pressable>
        </RNHostView>
        <Text textStyle={muted}>{`onLayout: ${layout || 'waiting'}`}</Text>
        <Text textStyle={ink}>Fills a 100×100 native frame</Text>
        <Row style={{ width: 100, height: 100 }}>
          <RNHostView>
            <View style={{ flex: 1, backgroundColor: '#9B59B6', borderRadius: 10, margin: 4 }} />
          </RNHostView>
        </Row>
        <Text textStyle={ink}>Matches a 50×50 child on both axes</Text>
        <Row style={{ padding: 8 }}>
          <RNHostView matchContents={{ vertical: true, horizontal: true }}>
            <View style={{ width: 50, height: 50, backgroundColor: '#E67E22', borderRadius: 10 }} />
          </RNHostView>
        </Row>
      </Column>
    </Host>
  );
}
