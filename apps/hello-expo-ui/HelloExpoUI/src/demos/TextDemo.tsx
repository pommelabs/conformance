import { Column, Host, Text, type UniversalFontWeight } from '@expo/ui';

import { muted, useInk } from './ink';

const WEIGHTS: UniversalFontWeight[] = ['100', '300', 'normal', '500', '600', 'bold', '900'];

export default function TextDemo() {
  const ink = useInk();
  return (
    <Host style={{ flex: 1 }}>
      <Column spacing={10} alignment="start" style={{ padding: 16 }}>
        <Text textStyle={{ ...ink, fontSize: 28, fontWeight: 'bold' }}>Large title</Text>
        <Text textStyle={{ ...ink, fontSize: 17 }}>Body text at 17pt</Text>
        <Text textStyle={muted}>Footnote at 12pt, grey</Text>
        {WEIGHTS.map((fontWeight) => (
          <Text key={fontWeight} textStyle={{ ...ink, fontWeight }}>{`fontWeight ${fontWeight}`}</Text>
        ))}
        <Text textStyle={{ ...ink, fontFamily: 'Courier' }}>fontFamily Courier</Text>
        <Text textStyle={{ color: '#FF375F', letterSpacing: 4 }}>letterSpacing 4, pink</Text>
        <Text textStyle={{ ...ink, lineHeight: 28 }}>
          {'lineHeight 28 on text that wraps onto a second line because it is long enough'}
        </Text>
        <Text textStyle={{ ...ink, textAlign: 'center' }} style={{ width: '100%' }}>
          textAlign center
        </Text>
        <Text textStyle={{ ...ink, textAlign: 'right' }} style={{ width: '100%' }}>
          textAlign right
        </Text>
        <Text textStyle={ink} numberOfLines={1}>
          {'numberOfLines 1: this sentence is far too long to fit on a single line of the screen'}
        </Text>
        <Text
          textStyle={{ color: '#FFFFFF' }}
          style={{ backgroundColor: '#5E5CE6', padding: 8, borderRadius: 6 }}>
          style: background, padding and radius
        </Text>
      </Column>
    </Host>
  );
}
