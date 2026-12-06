import { Column, Host, ScrollView, Text } from '@expo/ui';

import { muted, useInk } from './ink';

const COLORS = ['#FF453A', '#FF9F0A', '#FFD60A', '#30D158', '#64D2FF', '#0A84FF', '#BF5AF2'];

export default function ScrollViewDemo() {
  const ink = useInk();
  return (
    <Host style={{ flex: 1 }}>
      <Column spacing={12} style={{ padding: 16 }}>
        <Text textStyle={ink}>Horizontal, no indicators</Text>
        <ScrollView direction="horizontal" showsIndicators={false} style={{ height: 90 }}>
          {COLORS.concat(COLORS).map((color, i) => (
            <Column
              key={i}
              style={{ width: 80, height: 80, backgroundColor: color, borderRadius: 12 }}>
              <Text textStyle={{ color: '#FFFFFF' }}>{String(i + 1)}</Text>
            </Column>
          ))}
        </ScrollView>
        <Text textStyle={ink}>Vertical (default)</Text>
        <ScrollView style={{ height: 320, borderWidth: 1, borderColor: '#8E8E93', borderRadius: 8 }}>
          <Column spacing={8} style={{ padding: 8 }}>
            {Array.from({ length: 40 }, (_, i) => (
              <Text key={i} textStyle={i % 2 ? muted : ink}>{`Row ${i + 1}`}</Text>
            ))}
          </Column>
        </ScrollView>
      </Column>
    </Host>
  );
}
