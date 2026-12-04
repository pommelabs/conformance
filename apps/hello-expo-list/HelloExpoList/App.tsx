import { StatusBar } from 'expo-status-bar';
import { FlatList, Image, ImageSourcePropType, StyleSheet, Text, View } from 'react-native';
import { SafeAreaProvider, SafeAreaView } from 'react-native-safe-area-context';

type Fruit = { name: string; note: string; image: ImageSourcePropType };

// Bundled images: Metro copies them into the app bundle (assets/...) and
// React Native's RCTImageLoader decodes them with UIImage.
const FRUIT: Fruit[] = [
  { name: 'Apple', note: 'pomme', image: require('./assets/fruit/apple.png') },
  { name: 'Cherry', note: 'cerise', image: require('./assets/fruit/cherry.png') },
  { name: 'Banana', note: 'banane', image: require('./assets/fruit/banana.png') },
  { name: 'Grapes', note: 'raisin', image: require('./assets/fruit/grapes.png') },
  { name: 'Pear', note: 'poire', image: require('./assets/fruit/pear.png') },
  { name: 'Lemon', note: 'citron', image: require('./assets/fruit/lemon.png') },
];

// One remote image (dummyjson.com's placeholder service, free and without a
// key), loaded through NSURLSession. The rest are bundled, cycled to make a
// list long enough to scroll and recycle rows.
const ROWS = [
  {
    key: 'remote',
    name: 'Remote image',
    note: 'dummyjson.com, over the network',
    image: { uri: 'https://dummyjson.com/image/240x240/2e78b7/ffffff?text=URL' },
  },
  ...Array.from({ length: 30 }, (_, i) => ({ key: String(i), ...FRUIT[i % FRUIT.length] })),
];

export default function App() {
  return (
    <SafeAreaProvider>
      <SafeAreaView style={styles.screen}>
        <Text style={styles.title}>Fruit</Text>
        <FlatList
          data={ROWS}
          renderItem={({ item, index }) => (
            <View style={styles.row}>
              <Image source={item.image} style={styles.image} />
              <View style={styles.text}>
                <Text style={styles.name}>{item.name}</Text>
                <Text style={styles.note}>
                  {index === 0 ? item.note : `#${index} · ${item.note}`}
                </Text>
              </View>
            </View>
          )}
          ItemSeparatorComponent={() => <View style={styles.separator} />}
        />
        <StatusBar style="auto" />
      </SafeAreaView>
    </SafeAreaProvider>
  );
}

const styles = StyleSheet.create({
  screen: { flex: 1, backgroundColor: '#fff' },
  title: { fontSize: 28, fontWeight: '700', paddingHorizontal: 16, paddingVertical: 12 },
  row: { flexDirection: 'row', alignItems: 'center', paddingHorizontal: 16, paddingVertical: 10 },
  image: { width: 64, height: 64, borderRadius: 12 },
  text: { marginLeft: 14 },
  name: { fontSize: 18, fontWeight: '600' },
  note: { fontSize: 14, color: '#666', marginTop: 2 },
  separator: { height: StyleSheet.hairlineWidth, backgroundColor: '#ddd', marginLeft: 94 },
});
