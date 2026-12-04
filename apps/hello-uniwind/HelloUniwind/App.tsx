import './global.css';

import { StatusBar } from 'expo-status-bar';
import { useState } from 'react';
import { Pressable, Switch, Text, TextInput, View } from 'react-native';
import { SafeAreaProvider, SafeAreaView } from 'react-native-safe-area-context';
import {
  LayoutDirection,
  ScopedTheme,
  ScopedVariables,
  Uniwind,
  useCSSVariable,
  useResolveClassNames,
  useUniwind,
  withUniwind,
} from 'uniwind';

// Uniwind's Metro plugin swaps React Native's components for ones that take
// className. Every style in this app is a Tailwind class; there is no
// StyleSheet. Components from other packages get className from withUniwind.
const StyledSafeAreaView = withUniwind(SafeAreaView);

const PAGES = ['Style', 'Theme', 'Variants'] as const;
type Page = (typeof PAGES)[number];
const THEMES = ['light', 'dark', 'ocean'] as const;

export default function App() {
  const [page, setPage] = useState<Page>('Style');
  const { theme } = useUniwind();

  return (
    <SafeAreaProvider>
      <StyledSafeAreaView className="flex-1 bg-canvas">
        <View className="flex-row items-center justify-between px-4 pt-2 pb-1">
          <Text className="text-2xl font-bold text-ink">Uniwind</Text>
          <Text testID="theme-name" className="font-mono text-xs text-muted">
            theme: {theme}
          </Text>
        </View>

        {/* Page tabs: data-[selected=true]: styles the current one. */}
        <View className="mx-4 my-2 flex-row gap-1 rounded-xl bg-surface p-1">
          {PAGES.map((p) => (
            <Pressable
              key={p}
              testID={`tab-${p}`}
              data-selected={p === page}
              onPress={() => setPage(p)}
              className="flex-1 items-center rounded-lg py-2 data-[selected=true]:bg-accent active:opacity-60"
            >
              <Text
                data-selected={p === page}
                className="text-sm font-semibold text-muted data-[selected=true]:text-white"
              >
                {p}
              </Text>
            </Pressable>
          ))}
        </View>

        <View className="flex-1 px-4">
          {page === 'Style' && <StylePage />}
          {page === 'Theme' && <ThemePage />}
          {page === 'Variants' && <VariantsPage />}
        </View>
        <StatusBar style={theme === 'light' ? 'dark' : 'light'} />
      </StyledSafeAreaView>
    </SafeAreaProvider>
  );
}

function Label({ children }: { children: string }) {
  return <Text className="text-xs font-semibold uppercase tracking-widest text-muted">{children}</Text>;
}

// Layout, spacing, typography, colours, borders, radii, shadows, opacity,
// transforms and gradients.
function StylePage() {
  return (
    <View className="gap-3">
      <View className="card">
        <Label>Typography</Label>
        <Text className="text-3xl font-black text-ink">Heading 3xl</Text>
        <Text className="text-base text-ink">
          Base text with <Text className="font-bold text-brand">bold brand</Text>,{' '}
          <Text className="italic underline">italic underline</Text> and{' '}
          <Text className="line-through text-muted">struck</Text>.
        </Text>
        <Text className="text-center font-mono text-sm uppercase tracking-[4px] text-accent">mono · tracking</Text>
        <Text numberOfLines={1} className="text-right text-sm leading-5 text-muted">
          Right aligned, one line, truncated because this sentence is far too long to fit
        </Text>
      </View>

      <View className="card">
        <Label>Flex and spacing</Label>
        <View className="h-14 flex-row items-end justify-between rounded-md bg-canvas p-2">
          <View className="h-4 w-10 rounded-sm bg-red-500" />
          <View className="h-8 w-10 rounded-sm bg-amber-400" />
          <View className="h-10 grow mx-2 rounded-sm bg-emerald-500" />
          <View className="size-6 self-center rounded-sm bg-sky-500" />
        </View>
        <View className="flex-row flex-wrap gap-2">
          {['p-1', 'px-3 py-1', 'p-2', 'px-4'].map((pad) => (
            <View key={pad} className={`${pad} rounded border border-dashed border-accent`}>
              <Text className="text-xs text-ink">{pad}</Text>
            </View>
          ))}
          <View className="ml-auto w-1/4 rounded bg-brand-soft p-1">
            <Text className="text-center text-xs text-brand">w-1/4</Text>
          </View>
        </View>
      </View>

      <View className="card">
        <Label>Borders, shadows, opacity, transforms</Label>
        <View className="flex-row items-center justify-around py-1">
          <View className="size-12 rounded-full border-4 border-brand" />
          <View className="size-12 rounded-tl-3xl rounded-br-3xl border-2 border-t-8 border-sky-500 bg-sky-100" />
          <View className="size-12 rounded-xl bg-surface shadow-lg shadow-black/40" />
          <View className="size-12 rounded-xl bg-emerald-500 opacity-40" />
          <View className="size-12 rotate-12 scale-90 rounded-xl bg-amber-400" />
          <View className="size-12 rounded-xl bg-brand/30" />
        </View>
      </View>

      <View className="card">
        <Label>Gradients</Label>
        <View className="h-10 rounded-lg bg-linear-to-r from-pink-500 via-amber-300 to-sky-500" />
        <View className="h-10 rounded-lg bg-linear-to-b from-violet-600 to-transparent" />
        <View className="h-10 items-center justify-center rounded-lg bg-linear-45 from-emerald-400 to-cyan-600">
          <Text className="font-bold text-white">bg-linear-45</Text>
        </View>
      </View>
    </View>
  );
}

// Themes: light, dark and ocean via Uniwind.setTheme; CSS variables read
// from JavaScript; ScopedTheme, ScopedVariables and light-dark().
function ThemePage() {
  const { theme } = useUniwind();
  const accent = useCSSVariable('--color-accent');
  const brand = useCSSVariable('--color-brand');

  return (
    <View className="gap-3">
      <View className="card">
        <Label>Uniwind.setTheme</Label>
        <View className="flex-row gap-2">
          {THEMES.map((t) => (
            <Pressable
              key={t}
              testID={`theme-${t}`}
              data-selected={t === theme}
              onPress={() => Uniwind.setTheme(t)}
              className="flex-1 items-center rounded-lg border-2 border-muted/40 py-2 data-[selected=true]:border-accent"
            >
              <Text className="font-semibold capitalize text-ink">{t}</Text>
            </Pressable>
          ))}
        </View>
        <Text className="text-sm text-ink">
          <Text className="text-ink dark:text-amber-300">dark: variant</Text> ·{' '}
          <Text className="text-ink ocean:text-cyan-300">ocean: variant</Text>
        </Text>
      </View>

      <View className="card">
        <Label>useCSSVariable</Label>
        <View className="flex-row items-center gap-3">
          <View className="size-8 rounded-md" style={{ backgroundColor: String(accent) }} />
          <Text className="font-mono text-sm text-ink">--color-accent = {String(accent)}</Text>
        </View>
        <View className="flex-row items-center gap-3">
          <View className="size-8 rounded-md" style={{ backgroundColor: String(brand) }} />
          <Text className="font-mono text-sm text-ink">--color-brand = {String(brand)}</Text>
        </View>
      </View>

      <View className="flex-row gap-3">
        <ScopedTheme theme="dark">
          <View className="card flex-1">
            <Label>ScopedTheme dark</Label>
            <Text className="text-ink">Always dark</Text>
            <View className="h-6 rounded bg-adaptive" />
          </View>
        </ScopedTheme>
        <ScopedTheme theme="light">
          <View className="card flex-1">
            <Label>ScopedTheme light</Label>
            <Text className="text-ink">Always light</Text>
            <View className="h-6 rounded bg-adaptive" />
          </View>
        </ScopedTheme>
      </View>

      <ScopedVariables variables={{ '--color-accent': '#f97316', '--color-surface': '#fff7ed' }}>
        <View className="card border border-accent">
          <Label>ScopedVariables</Label>
          <Text className="font-semibold text-accent">accent overridden to orange here</Text>
        </View>
      </ScopedVariables>

      <View className="card">
        <Label>@utility with CSS functions</Label>
        <View className="h-hairline bg-ink" />
        <View className="flex-row items-center gap-2">
          <View className="h-4 w-ratio bg-accent" />
          <Text className="text-scaled text-ink">fontScale(15), pixelRatio(20), hairlineWidth()</Text>
        </View>
      </View>
    </View>
  );
}

// A third-party-style component that only knows style props; withUniwind
// gives it className and maps colour props to *ClassName.
function Swatch({ style, color, label }: { style?: object; color?: string; label: string }) {
  return (
    <View style={style}>
      <View style={{ width: 16, height: 16, borderRadius: 4, backgroundColor: color }} />
      <Text style={{ color, fontWeight: '600' }}>{label}</Text>
    </View>
  );
}
const StyledSwatch = withUniwind(Swatch);

// Breakpoints, platform variants, interaction states, data attributes, RTL,
// withUniwind and useResolveClassNames.
function VariantsPage() {
  const [on, setOn] = useState(true);
  const [taps, setTaps] = useState(0);
  const resolved = useResolveClassNames('bg-accent rounded-md p-2');

  return (
    <View className="gap-3">
      <View className="card">
        <Label>Breakpoints (402pt wide)</Label>
        <View className="flex-row gap-2">
          <Text className="rounded bg-red-200 px-2 py-1 text-xs phone:bg-emerald-300">phone: ≥400 on</Text>
          <Text className="rounded bg-emerald-300 px-2 py-1 text-xs md:bg-red-200">md: ≥768 off</Text>
          <Text className="rounded bg-emerald-300 px-2 py-1 text-xs max-sm:font-bold">max-sm: bold</Text>
        </View>
      </View>

      <View className="card">
        <Label>Platform</Label>
        <View className="flex-row gap-2">
          <Text className="rounded bg-red-200 px-2 py-1 text-xs ios:bg-emerald-300">ios:</Text>
          <Text className="rounded bg-red-200 px-2 py-1 text-xs native:bg-emerald-300">native:</Text>
          <Text className="rounded bg-emerald-300 px-2 py-1 text-xs android:bg-red-200">android: off</Text>
          <Text className="rounded bg-emerald-300 px-2 py-1 text-xs web:bg-red-200">web: off</Text>
        </View>
      </View>

      <View className="card">
        <Label>States</Label>
        <View className="flex-row items-center gap-2">
          <Pressable
            testID="press-me"
            onPress={() => setTaps((n) => n + 1)}
            className="rounded-lg bg-accent px-4 py-2 active:scale-95 active:bg-brand"
          >
            <Text className="font-semibold text-white">Tapped {taps}</Text>
          </Pressable>
          <Pressable disabled className="rounded-lg bg-accent px-4 py-2 disabled:bg-muted/40">
            <Text className="font-semibold text-white">disabled:</Text>
          </Pressable>
          <Switch
            value={on}
            onValueChange={setOn}
            trackColorOnClassName="accent-emerald-500"
            thumbColorClassName="accent-white"
          />
        </View>
        <TextInput
          testID="input"
          placeholder="focus: ring"
          placeholderTextColorClassName="accent-muted"
          className="rounded-lg border-2 border-muted/40 px-3 py-2 text-ink focus:border-brand"
        />
      </View>

      <View className="card">
        {/* On native, LayoutDirection sets the direction rtl: and ltr: see; it
            doesn't mirror the layout (that follows I18nManager). */}
        <Label>RTL and LayoutDirection</Label>
        <LayoutDirection rtl>
          <View className="flex-row items-center gap-2">
            <View className="size-5 rounded-full bg-brand" />
            <Text className="flex-1 text-ink rtl:text-brand">rtl: inside LayoutDirection rtl</Text>
          </View>
        </LayoutDirection>
        <View className="flex-row items-center gap-2">
          <View className="size-5 rounded-full bg-accent" />
          <Text className="flex-1 text-ink ltr:text-accent">ltr: everywhere else</Text>
        </View>
      </View>

      <View className="card">
        <Label>withUniwind, useResolveClassNames</Label>
        <View className="flex-row items-center gap-3">
          <StyledSwatch label="colorClassName" className="flex-row items-center gap-2" colorClassName="accent-brand" />
          <View style={resolved}>
            <Text className="text-xs text-white">resolved style</Text>
          </View>
        </View>
      </View>
    </View>
  );
}
