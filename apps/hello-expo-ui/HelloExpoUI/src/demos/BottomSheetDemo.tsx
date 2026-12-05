import { BottomSheet, Button, Column, Host, Text, type SnapPoint } from '@expo/ui';
import { useState } from 'react';

import { muted, useInk } from './ink';

const SHEETS: { label: string; snapPoints?: SnapPoint[] }[] = [
  { label: 'Default' },
  { label: 'Half', snapPoints: ['half'] },
  { label: 'Half and full', snapPoints: ['half', 'full'] },
  { label: 'Fraction 0.3', snapPoints: [{ fraction: 0.3 }] },
  { label: 'Height 250', snapPoints: [{ height: 250 }] },
];

export default function BottomSheetDemo() {
  const ink = useInk();
  const [open, setOpen] = useState<number | null>(null);
  const sheet = open == null ? null : SHEETS[open];
  return (
    <Host style={{ flex: 1 }}>
      <Column spacing={12} style={{ padding: 16 }}>
        {SHEETS.map((s, i) => (
          <Button key={s.label} label={`Open: ${s.label}`} onPress={() => setOpen(i)} />
        ))}
        <BottomSheet
          isPresented={sheet != null}
          onDismiss={() => setOpen(null)}
          snapPoints={sheet?.snapPoints}
          showDragIndicator
          contentPadding={{ top: 24, left: 16, right: 16, bottom: 16 }}
          testID="bottom-sheet">
          <Column spacing={12}>
            <Text textStyle={{ ...ink, fontSize: 20, fontWeight: 'bold' }}>{sheet?.label ?? ''}</Text>
            <Text textStyle={muted}>Drag down or tap Close to dismiss.</Text>
            <Button label="Close" variant="outlined" onPress={() => setOpen(null)} />
          </Column>
        </BottomSheet>
      </Column>
    </Host>
  );
}
