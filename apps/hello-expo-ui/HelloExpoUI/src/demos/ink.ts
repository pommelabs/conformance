import type { UniversalTextStyle } from '@expo/ui';
import { useColorScheme } from 'react-native';

// Universal Text doesn't follow the colour scheme on its own, so the demos
// pick black or white text as Expo's own examples do.
export function useInk(): UniversalTextStyle {
  return { color: useColorScheme() === 'dark' ? '#FFFFFF' : '#000000' };
}

export const muted: UniversalTextStyle = { fontSize: 12, color: '#8E8E93' };
