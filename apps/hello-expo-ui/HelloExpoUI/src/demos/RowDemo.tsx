import { Column, Host, Row, Text } from '@expo/ui';

import { useInk } from './ink';

const chip = (color: string) =>
  ({ paddingHorizontal: 10, paddingVertical: 6, backgroundColor: color, borderRadius: 12 }) as const;

export default function RowDemo() {
  const ink = useInk();
  return (
    <Host style={{ flex: 1 }}>
      <Column spacing={20} style={{ padding: 16 }}>
        {(['start', 'center', 'end'] as const).map((alignment) => (
          <Row
            key={alignment}
            alignment={alignment}
            spacing={8}
            style={{ height: 64, borderWidth: 1, borderColor: '#8E8E93', borderRadius: 8 }}>
            <Text textStyle={ink}>{alignment}</Text>
            <Column style={chip('#FF9F0A55')}>
              <Text textStyle={ink}>tall</Text>
              <Text textStyle={ink}>chip</Text>
            </Column>
            <Column style={chip('#30D15855')}>
              <Text textStyle={ink}>short</Text>
            </Column>
          </Row>
        ))}
        <Row spacing={24} style={{ paddingVertical: 8 }}>
          <Text textStyle={ink}>spacing</Text>
          <Text textStyle={ink}>24</Text>
          <Text textStyle={ink}>between</Text>
        </Row>
        <Row style={{ width: '100%' }}>
          <Column style={{ ...chip('#BF5AF255'), width: '30%' }}>
            <Text textStyle={ink}>30%</Text>
          </Column>
          <Column style={{ ...chip('#64D2FF55'), width: '70%' }}>
            <Text textStyle={ink}>70%</Text>
          </Column>
        </Row>
      </Column>
    </Host>
  );
}
