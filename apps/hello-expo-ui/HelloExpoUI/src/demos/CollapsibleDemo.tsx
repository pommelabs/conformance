import { Collapsible, Column, Host, Text } from '@expo/ui';
import { useState } from 'react';

import { muted, useInk } from './ink';

export default function CollapsibleDemo() {
  const ink = useInk();
  const [first, setFirst] = useState(true);
  const [second, setSecond] = useState(false);
  return (
    <Host style={{ flex: 1 }}>
      <Column spacing={16} alignment="start" style={{ padding: 16 }}>
        <Collapsible label="Shipping" isOpen={first} onOpenChange={setFirst}>
          <Column spacing={4} alignment="start">
            <Text textStyle={ink}>Free over $50.</Text>
            <Text textStyle={muted}>Usually arrives in 3 to 5 days.</Text>
          </Column>
        </Collapsible>
        <Collapsible
          label="Returns (styled label)"
          labelStyle={{ color: '#FF9F0A', fontWeight: 'bold' }}
          isOpen={second}
          onOpenChange={setSecond}>
          <Text textStyle={ink}>Return within 30 days.</Text>
        </Collapsible>
        <Text textStyle={muted}>{`open: ${first}, ${second}`}</Text>
      </Column>
    </Host>
  );
}
