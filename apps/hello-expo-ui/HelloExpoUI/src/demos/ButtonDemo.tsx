import { Button, Column, Host, Icon, Row, Text } from '@expo/ui';
import { useState } from 'react';

import { useInk } from './ink';

export default function ButtonDemo() {
  const ink = useInk();
  const [count, setCount] = useState(0);
  return (
    <Host style={{ flex: 1 }}>
      <Column spacing={14} style={{ padding: 16 }}>
        <Text textStyle={{ ...ink, fontSize: 20 }} testID="button-count">{`Pressed ${count} times`}</Text>
        <Button label="Filled (default)" onPress={() => setCount((c) => c + 1)} />
        <Button label="Outlined" variant="outlined" onPress={() => setCount((c) => c + 1)} />
        <Button label="Text" variant="text" onPress={() => setCount((c) => c + 1)} />
        <Button label="Disabled" disabled onPress={() => setCount((c) => c + 100)} />
        <Button onPress={() => setCount(0)} variant="outlined">
          <Row spacing={6}>
            <Icon name="arrow.counterclockwise" size={16} color="#0A84FF" />
            <Text textStyle={{ color: '#0A84FF' }}>Custom content: reset</Text>
          </Row>
        </Button>
        <Button
          label="Styled"
          onPress={() => setCount((c) => c + 1)}
          style={{ paddingHorizontal: 24, borderRadius: 20 }}
        />
      </Column>
    </Host>
  );
}
