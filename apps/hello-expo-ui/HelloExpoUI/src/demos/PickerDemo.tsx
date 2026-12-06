import { Column, Host, Picker, Text } from '@expo/ui';
import { useState } from 'react';

import { useInk } from './ink';

const FRUIT = ['Apple', 'Banana', 'Cherry', 'Grape', 'Raisin'];

export default function PickerDemo() {
  const ink = useInk();
  const [fruit, setFruit] = useState('Apple');
  const [size, setSize] = useState(2);
  return (
    <Host style={{ flex: 1 }}>
      <Column spacing={12} style={{ padding: 16 }}>
        <Text textStyle={ink}>{`Menu (default), string values: ${fruit}`}</Text>
        <Picker selectedValue={fruit} onValueChange={setFruit} testID="picker-fruit">
          {FRUIT.map((f) => (
            <Picker.Item key={f} label={f} value={f} />
          ))}
        </Picker>
        <Text textStyle={ink}>{`Wheel, number values: ${size}`}</Text>
        <Picker selectedValue={size} onValueChange={setSize} appearance="wheel">
          {[1, 2, 3, 4, 5].map((n) => (
            <Picker.Item key={n} label={`Size ${n}`} value={n} />
          ))}
        </Picker>
        <Text textStyle={ink}>Disabled</Text>
        <Picker selectedValue="b" onValueChange={() => {}} enabled={false} accessibilityLabel="Disabled">
          <Picker.Item label="A" value="a" />
          <Picker.Item label="B" value="b" />
        </Picker>
      </Column>
    </Host>
  );
}
