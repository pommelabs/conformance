import { Host, Icon, List, ListItem } from '@expo/ui';
import { useRouter } from 'expo-router';
import { StatusBar } from 'expo-status-bar';

import { DEMOS } from '../demos';

// The home screen is itself a universal List: one row per component on
// https://docs.expo.dev/versions/latest/sdk/ui/universal/.
export default function Home() {
  const router = useRouter();
  return (
    <Host style={{ flex: 1 }}>
      <List>
        {DEMOS.map((demo) => (
          <ListItem
            key={demo.slug}
            testID={`demo-${demo.slug}`}
            onPress={() => router.push(`/${demo.slug}`)}
            leading={<Icon name={demo.icon} size={20} color="#0A84FF" />}
            trailing={<Icon name="chevron.right" size={14} color="gray" />}
            supportingText={demo.summary}>
            {demo.title}
          </ListItem>
        ))}
      </List>
      <StatusBar style="auto" />
    </Host>
  );
}
