import { Column, Host, Text } from '@expo/ui';

import { muted, useInk } from './ink';

const box = { padding: 8, backgroundColor: '#0A84FF33', borderRadius: 8 } as const;

export default function ColumnDemo() {
  const ink = useInk();
  return (
    <Host style={{ flex: 1 }}>
      <Column spacing={16} style={{ padding: 16 }}>
        {(['start', 'center', 'end'] as const).map((alignment) => (
          <Column
            key={alignment}
            alignment={alignment}
            spacing={4}
            style={{ ...box, width: '100%', borderWidth: 1, borderColor: '#0A84FF' }}>
            <Text textStyle={ink}>{`alignment="${alignment}"`}</Text>
            <Text textStyle={muted}>short</Text>
            <Text textStyle={muted}>a longer second line</Text>
          </Column>
        ))}
        <Column spacing={0} style={{ ...box, opacity: 0.5 }}>
          <Text textStyle={ink}>spacing 0, opacity 0.5</Text>
          <Text textStyle={ink}>no gap above</Text>
        </Column>
        <Column style={{ ...box, width: '50%', height: 60 }}>
          <Text textStyle={ink}>50% wide, 60pt high</Text>
        </Column>
        <Column hidden>
          <Text textStyle={ink}>hidden: never shown</Text>
        </Column>
      </Column>
    </Host>
  );
}
