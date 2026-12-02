/**
 * hello-rn-query: fetches a few quotes from a free public API with
 * TanStack Query (React Query), through React Native's fetch, which goes
 * through NSURLSession on iOS.
 *
 * The request asks the server to wait before answering, and a timer keeps
 * counting while it does: if network I/O blocked the JavaScript thread,
 * the count would stall.
 *
 * @format
 */

import { useEffect, useState } from 'react';
import {
  ActivityIndicator,
  ScrollView,
  StatusBar,
  StyleSheet,
  Text,
  View,
} from 'react-native';
import {
  QueryClient,
  QueryClientProvider,
  useQuery,
} from '@tanstack/react-query';
import {
  SafeAreaProvider,
  useSafeAreaInsets,
} from 'react-native-safe-area-context';

export const QUOTES_URL = 'https://dummyjson.com/quotes?limit=3&delay=1500';

type Quote = { id: number; quote: string; author: string };
type Quotes = { quotes: Quote[]; total: number };

const queryClient = new QueryClient({
  defaultOptions: { queries: { retry: 1 } },
});

async function fetchQuotes(): Promise<Quotes> {
  const response = await fetch(QUOTES_URL, {
    headers: { Accept: 'application/json' },
  });
  if (!response.ok) {
    throw new Error(`HTTP ${response.status}`);
  }
  return response.json();
}

function App() {
  return (
    <QueryClientProvider client={queryClient}>
      <SafeAreaProvider>
        <StatusBar barStyle="dark-content" />
        <Quotes />
      </SafeAreaProvider>
    </QueryClientProvider>
  );
}

/** Ticks every 100 ms while the request is in flight. */
function useTicks(running: boolean) {
  const [ticks, setTicks] = useState(0);
  useEffect(() => {
    if (!running) {
      return;
    }
    const timer = setInterval(() => setTicks(t => t + 1), 100);
    return () => clearInterval(timer);
  }, [running]);
  return ticks;
}

function Quotes() {
  const insets = useSafeAreaInsets();
  const { data, error, isPending, isFetching } = useQuery({
    queryKey: ['quotes'],
    queryFn: fetchQuotes,
  });
  const ticks = useTicks(isPending);

  return (
    <ScrollView
      testID="quotes"
      style={styles.screen}
      contentContainerStyle={[
        styles.content,
        { paddingTop: insets.top + 24, paddingBottom: insets.bottom + 24 },
      ]}
    >
      <Text style={styles.title}>React Query</Text>
      <Text style={styles.subtitle}>dummyjson.com/quotes</Text>

      {isPending && (
        <View testID="loading" style={styles.loading}>
          <ActivityIndicator size="large" color="#0a7ea4" />
          <Text style={styles.status}>
            Loading… {(ticks / 10).toFixed(1)} s
          </Text>
        </View>
      )}

      {error && (
        <Text testID="error" style={[styles.status, styles.error]}>
          {String(error.message ?? error)}
        </Text>
      )}

      {data && (
        <>
          <Text testID="status" style={styles.status}>
            {data.quotes.length} of {data.total} quotes
            {isFetching ? ' · refreshing' : ''}
          </Text>
          {data.quotes.map(q => (
            <View key={q.id} testID={`quote-${q.id}`} style={styles.card}>
              <Text style={styles.quote}>“{q.quote}”</Text>
              <Text style={styles.author}>{q.author}</Text>
            </View>
          ))}
        </>
      )}
    </ScrollView>
  );
}

const styles = StyleSheet.create({
  screen: { flex: 1, backgroundColor: '#f3f3f3' },
  content: { paddingHorizontal: 24 },
  title: { fontSize: 32, fontWeight: '700', color: '#000' },
  subtitle: { fontSize: 15, color: '#555', marginTop: 4, marginBottom: 24 },
  loading: { alignItems: 'center', marginTop: 48 },
  status: { fontSize: 15, color: '#333', marginTop: 12, marginBottom: 12 },
  error: { color: '#c00' },
  card: {
    backgroundColor: '#fff',
    borderRadius: 16,
    padding: 20,
    marginBottom: 16,
  },
  quote: { fontSize: 17, lineHeight: 24, color: '#000' },
  author: { fontSize: 15, color: '#555', marginTop: 12, fontWeight: '600' },
});

export default App;
