import { Checkbox, Column, Host, Text } from '@expo/ui';
import { useState } from 'react';

import { useInk } from './ink';

const TOPPINGS = ['Cheese', 'Mushrooms', 'Olives', 'Pineapple'];

export default function CheckboxDemo() {
  const ink = useInk();
  const [chosen, setChosen] = useState<string[]>(['Cheese']);
  const toggle = (name: string) => (on: boolean) =>
    setChosen((prev) => (on ? [...prev, name] : prev.filter((t) => t !== name)));
  return (
    <Host style={{ flex: 1 }}>
      <Column spacing={12} alignment="start" style={{ padding: 16 }}>
        {TOPPINGS.map((name) => (
          <Checkbox
            key={name}
            label={name}
            value={chosen.includes(name)}
            onValueChange={toggle(name)}
            testID={`checkbox-${name.toLowerCase()}`}
          />
        ))}
        <Checkbox label="Disabled, checked" value disabled onValueChange={() => {}} />
        <Checkbox value={chosen.length === TOPPINGS.length} onValueChange={(on) => setChosen(on ? TOPPINGS : [])} />
        <Text textStyle={ink}>{`Chosen: ${chosen.join(', ') || 'none'}`}</Text>
      </Column>
    </Host>
  );
}
