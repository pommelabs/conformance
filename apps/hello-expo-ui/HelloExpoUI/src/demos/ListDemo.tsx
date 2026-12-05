import { Host, Icon, List, ListItem, Row, Text } from '@expo/ui';
import { useCallback, useState } from 'react';

import { useInk } from './ink';

type Contact = { id: string; name: string };

const CONTACTS: Contact[] = Array.from({ length: 1000 }, (_, i) => ({
  id: String(i),
  name: `Contact ${i + 1}`,
}));
const keyExtractor = (c: Contact) => c.id;

export default function ListDemo() {
  const ink = useInk();
  const [selected, setSelected] = useState('nothing');
  const [refreshes, setRefreshes] = useState(0);

  const onRefresh = async () => {
    await new Promise((resolve) => setTimeout(resolve, 1000));
    setRefreshes((n) => n + 1);
  };
  const renderContact = useCallback(
    ({ item }: { item: Contact }) => (
      <ListItem onPress={() => setSelected(item.name)}>{item.name}</ListItem>
    ),
    []
  );

  return (
    <Host style={{ flex: 1 }}>
      <List onRefresh={onRefresh} testID="list">
        <ListItem supportingText={`Refreshed ${refreshes} times; pull down to refresh`}>
          {`Selected: ${selected}`}
        </ListItem>
        <ListItem
          onPress={() => setSelected('Profile')}
          trailing={<Icon name="chevron.right" size={14} color="gray" />}
          supportingText="Shorthand trailing and supportingText">
          Profile
        </ListItem>
        <ListItem
          onPress={() => setSelected('Wi-Fi')}
          leading={<Icon name="wifi" size={20} color="#0A84FF" />}
          trailing={<Text textStyle={{ color: 'gray' }}>Home</Text>}>
          Wi-Fi
        </ListItem>
        <ListItem onPress={() => setSelected('Favourite')}>
          <ListItem.Leading>
            <Icon name="star.fill" size={20} color="#FFD60A" />
          </ListItem.Leading>
          <Row spacing={0}>
            <Text textStyle={{ color: 'gray' }}>{'#42: '}</Text>
            <Text textStyle={ink}>Compound slots</Text>
          </Row>
          <ListItem.Supporting>ListItem.Leading, Trailing and Supporting</ListItem.Supporting>
          <ListItem.Trailing>
            <Icon name="ellipsis" size={16} color="gray" />
          </ListItem.Trailing>
        </ListItem>
        <List.ForEach data={CONTACTS} keyExtractor={keyExtractor} estimatedItemSize={44}>
          {renderContact}
        </List.ForEach>
      </List>
    </Host>
  );
}
