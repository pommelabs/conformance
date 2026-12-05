import {
  Button,
  FieldGroup,
  getFieldItemPosition,
  Host,
  Picker,
  Slider,
  Switch,
  Text,
} from '@expo/ui';
import { useState } from 'react';

import { muted, useInk } from './ink';

export default function FieldGroupDemo() {
  const ink = useInk();
  const [notifications, setNotifications] = useState(true);
  const [sounds, setSounds] = useState(false);
  const [share, setShare] = useState(false);
  const [brightness, setBrightness] = useState(0.7);
  const [theme, setTheme] = useState('system');
  return (
    <Host style={{ flex: 1 }}>
      <FieldGroup>
        <Text textStyle={ink}>An implicit section: rows outside any Section</Text>
        <FieldGroup.Section title="Notifications">
          <Switch label="Push" value={notifications} onValueChange={setNotifications} />
          <Switch label="Sounds" value={sounds} onValueChange={setSounds} disabled={!notifications} />
        </FieldGroup.Section>
        <FieldGroup.Section title="Display" titleUppercase>
          <Slider value={brightness} onValueChange={setBrightness} />
          <Picker selectedValue={theme} onValueChange={setTheme} accessibilityLabel="Theme">
            <Picker.Item label="System" value="system" />
            <Picker.Item label="Light" value="light" />
            <Picker.Item label="Dark" value="dark" />
          </Picker>
        </FieldGroup.Section>
        <FieldGroup.Section>
          <FieldGroup.SectionHeader>
            <Text textStyle={{ ...ink, fontSize: 16, fontWeight: '700' }}>Privacy</Text>
          </FieldGroup.SectionHeader>
          <Switch label="Share usage" value={share} onValueChange={setShare} />
          <FieldGroup.SectionFooter>
            <Text textStyle={muted}>Helps us improve the app. You can turn this off at any time.</Text>
          </FieldGroup.SectionFooter>
        </FieldGroup.Section>
        <FieldGroup.Section title="About">
          <Text textStyle={ink}>Version 1.0.0</Text>
          <Text textStyle={muted}>{`Row positions: ${[0, 1, 2]
            .map((i) => getFieldItemPosition(i, 3))
            .join(', ')}`}</Text>
          <Button label="Reset" variant="text" onPress={() => setBrightness(0.7)} />
        </FieldGroup.Section>
      </FieldGroup>
    </Host>
  );
}
