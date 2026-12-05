import { Column, Host, Slider, Text } from '@expo/ui';
import { useState } from 'react';

import { muted, useInk } from './ink';

export default function SliderDemo() {
  const ink = useInk();
  const [volume, setVolume] = useState(0.5);
  const [stepped, setStepped] = useState(40);
  return (
    <Host style={{ flex: 1 }}>
      <Column spacing={12} style={{ padding: 16 }}>
        <Text textStyle={ink}>{`Continuous 0 to 1: ${volume.toFixed(2)}`}</Text>
        <Slider value={volume} onValueChange={setVolume} testID="slider-volume" />
        <Text textStyle={ink}>{`Stepped 0 to 100 by 10: ${stepped}`}</Text>
        <Slider value={stepped} onValueChange={setStepped} min={0} max={100} step={10} />
        <Text textStyle={muted}>Disabled at 0.25</Text>
        <Slider value={0.25} onValueChange={() => {}} disabled />
      </Column>
    </Host>
  );
}
