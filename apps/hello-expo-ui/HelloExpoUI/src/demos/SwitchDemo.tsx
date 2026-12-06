import { Column, Host, Switch, Text } from '@expo/ui';
import { useState } from 'react';

import { useInk } from './ink';

export default function SwitchDemo() {
  const ink = useInk();
  const [wifi, setWifi] = useState(true);
  const [bluetooth, setBluetooth] = useState(false);
  return (
    <Host style={{ flex: 1 }}>
      <Column spacing={16} style={{ padding: 16 }}>
        <Switch label="Wi-Fi" value={wifi} onValueChange={setWifi} testID="switch-wifi" />
        <Switch label="Bluetooth" value={bluetooth} onValueChange={setBluetooth} />
        <Switch label="Disabled on" value disabled onValueChange={() => {}} />
        <Switch label="Disabled off" value={false} disabled onValueChange={() => {}} />
        <Switch value={wifi} onValueChange={setWifi} />
        <Text textStyle={ink}>{`Wi-Fi ${wifi ? 'on' : 'off'}, Bluetooth ${bluetooth ? 'on' : 'off'}`}</Text>
      </Column>
    </Host>
  );
}

