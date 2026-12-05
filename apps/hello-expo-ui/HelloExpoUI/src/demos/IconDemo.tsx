import { Column, Host, Icon, Row, Text, type IconName } from '@expo/ui';

import { muted, useInk } from './ink';

const SYMBOLS: IconName[] = ['star.fill', 'heart.fill', 'bell', 'gearshape', 'trash', 'paperplane'];

// SF Symbols on iOS. Icon.select({ ios, android }) picks a Material Symbol on
// Android; this app only names the iOS side, as it's built for iOS.
const CHECK = Icon.select({ ios: 'checkmark.circle.fill', android: { uri: '' } });

export default function IconDemo() {
  const ink = useInk();
  return (
    <Host style={{ flex: 1 }}>
      <Column spacing={18} alignment="start" style={{ padding: 16 }}>
        <Text textStyle={ink}>Default size and colour</Text>
        <Row spacing={16}>
          {SYMBOLS.map((name) => (
            <Icon key={String(name)} name={name} />
          ))}
        </Row>
        <Text textStyle={ink}>Sizes 12, 20, 32, 48</Text>
        <Row spacing={16} alignment="end">
          {[12, 20, 32, 48].map((size) => (
            <Icon key={size} name="star.fill" size={size} color="#FFD60A" />
          ))}
        </Row>
        <Text textStyle={ink}>Colours</Text>
        <Row spacing={16}>
          {['#FF453A', '#30D158', '#0A84FF', '#BF5AF2'].map((color) => (
            <Icon key={color} name="circle.fill" size={28} color={color} />
          ))}
        </Row>
        <Row spacing={8}>
          <Icon name={CHECK} size={24} color="#30D158" accessibilityLabel="Done" />
          <Text textStyle={muted}>Icon.select with an accessibility label</Text>
        </Row>
        <Icon
          name="globe"
          size={32}
          color="#FFFFFF"
          style={{ backgroundColor: '#0A84FF', padding: 10, borderRadius: 12 }}
        />
      </Column>
    </Host>
  );
}
