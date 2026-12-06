import { Stack, useLocalSearchParams } from 'expo-router';
import { Text, View } from 'react-native';

import { DEMOS } from '../demos';

export default function DemoScreen() {
  const { demo: slug } = useLocalSearchParams<{ demo: string }>();
  const demo = DEMOS.find((d) => d.slug === slug);
  if (!demo) {
    return (
      <View style={{ flex: 1, alignItems: 'center', justifyContent: 'center' }}>
        <Stack.Screen options={{ title: 'Not found' }} />
        <Text>No demo named {slug}</Text>
      </View>
    );
  }
  const Demo = demo.component;
  return (
    <>
      <Stack.Screen options={{ title: demo.title }} />
      <Demo />
    </>
  );
}
