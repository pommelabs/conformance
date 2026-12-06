import { Column, Host, Row, Spacer, Text } from '@expo/ui';

import { muted, useInk } from './ink';

const bar = { borderWidth: 1, borderColor: '#8E8E93', borderRadius: 8, padding: 8 } as const;

export default function SpacerDemo() {
  const ink = useInk();
  return (
    <Host style={{ flex: 1 }}>
      <Column spacing={16} style={{ padding: 16 }}>
        <Text textStyle={muted}>Flexible spacer pushes the ends apart</Text>
        <Row style={{ ...bar, width: '100%' }}>
          <Text textStyle={ink}>Left</Text>
          <Spacer flexible />
          <Text textStyle={ink}>Right</Text>
        </Row>
        <Text textStyle={muted}>Fixed 40pt spacer</Text>
        <Row style={bar}>
          <Text textStyle={ink}>A</Text>
          <Spacer size={40} />
          <Text textStyle={ink}>B</Text>
        </Row>
        <Text textStyle={muted}>Two flexible spacers centre the middle item</Text>
        <Row style={{ ...bar, width: '100%' }}>
          <Text textStyle={ink}>1</Text>
          <Spacer flexible />
          <Text textStyle={ink}>2</Text>
          <Spacer flexible />
          <Text textStyle={ink}>3</Text>
        </Row>
        <Text textStyle={muted}>Vertical spacer in a 140pt column</Text>
        <Column style={{ ...bar, height: 140 }}>
          <Text textStyle={ink}>Top</Text>
          <Spacer flexible />
          <Text textStyle={ink}>Bottom</Text>
        </Column>
        <Row style={bar}>
          <Text textStyle={ink}>Spacer with a background</Text>
          <Spacer size={24} style={{ backgroundColor: '#FF9F0A', height: 12 }} />
        </Row>
      </Column>
    </Host>
  );
}
