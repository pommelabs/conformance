import type { IconName } from '@expo/ui';
import type { ComponentType } from 'react';

import BottomSheetDemo from './BottomSheetDemo';
import ButtonDemo from './ButtonDemo';
import CheckboxDemo from './CheckboxDemo';
import CollapsibleDemo from './CollapsibleDemo';
import ColumnDemo from './ColumnDemo';
import FieldGroupDemo from './FieldGroupDemo';
import HostDemo from './HostDemo';
import IconDemo from './IconDemo';
import ListDemo from './ListDemo';
import PickerDemo from './PickerDemo';
import RNHostViewDemo from './RNHostViewDemo';
import RowDemo from './RowDemo';
import ScrollViewDemo from './ScrollViewDemo';
import SliderDemo from './SliderDemo';
import SpacerDemo from './SpacerDemo';
import SwitchDemo from './SwitchDemo';
import TextDemo from './TextDemo';
import TextInputDemo from './TextInputDemo';

export type Demo = {
  slug: string;
  title: string;
  summary: string;
  icon: IconName;
  component: ComponentType;
};

// One entry per component on the Expo UI universal page, in its order.
export const DEMOS: Demo[] = [
  { slug: 'bottom-sheet', title: 'BottomSheet', summary: 'Modal sheet with snap points', icon: 'rectangle.bottomhalf.filled', component: BottomSheetDemo },
  { slug: 'button', title: 'Button', summary: 'Filled, outlined, text, disabled, custom content', icon: 'hand.tap', component: ButtonDemo },
  { slug: 'checkbox', title: 'Checkbox', summary: 'Labelled and bare, disabled', icon: 'checkmark.square', component: CheckboxDemo },
  { slug: 'collapsible', title: 'Collapsible', summary: 'Disclosure sections', icon: 'chevron.down.circle', component: CollapsibleDemo },
  { slug: 'column', title: 'Column', summary: 'Vertical stack, alignment, spacing, style', icon: 'square.split.1x2', component: ColumnDemo },
  { slug: 'field-group', title: 'FieldGroup', summary: 'Settings-style form sections', icon: 'list.bullet.rectangle', component: FieldGroupDemo },
  { slug: 'host', title: 'Host', summary: 'matchContents, colorScheme, layoutDirection', icon: 'square.dashed', component: HostDemo },
  { slug: 'icon', title: 'Icon', summary: 'SF Symbols, sizes, colours', icon: 'star', component: IconDemo },
  { slug: 'list', title: 'List', summary: 'ListItem slots, List.ForEach, pull to refresh', icon: 'list.bullet', component: ListDemo },
  { slug: 'picker', title: 'Picker', summary: 'Menu and wheel', icon: 'filemenu.and.selection', component: PickerDemo },
  { slug: 'rn-host-view', title: 'RNHostView', summary: 'React Native views inside native layout', icon: 'square.on.square', component: RNHostViewDemo },
  { slug: 'row', title: 'Row', summary: 'Horizontal stack, alignment, percentages', icon: 'square.split.2x1', component: RowDemo },
  { slug: 'scroll-view', title: 'ScrollView', summary: 'Vertical and horizontal', icon: 'scroll', component: ScrollViewDemo },
  { slug: 'slider', title: 'Slider', summary: 'Continuous and stepped', icon: 'slider.horizontal.3', component: SliderDemo },
  { slug: 'spacer', title: 'Spacer', summary: 'Fixed and flexible', icon: 'arrow.left.and.right', component: SpacerDemo },
  { slug: 'switch', title: 'Switch', summary: 'Toggles, disabled', icon: 'switch.2', component: SwitchDemo },
  { slug: 'text', title: 'Text', summary: 'Sizes, weights, alignment, line limits', icon: 'textformat', component: TextDemo },
  { slug: 'text-input', title: 'TextInput', summary: 'Refs, native state, worklets, keyboards', icon: 'character.cursor.ibeam', component: TextInputDemo },
];
