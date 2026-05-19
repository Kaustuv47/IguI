# igui Roadmap

---

## ✅ Frontend — AppBar (COMPLETE)

All 34 AppBar constructor parameters audited against Flutter source.
File: `lib/frontend/features/appbar/appbar_builder.dart`
Top-level JSON key: `"appBar": { ... }`

### Implemented (30 / 34)

| JSON key | AppBar param | Notes |
|---|---|---|
| `title` | `title` | string → Text widget |
| `titleTextStyle` | `titleTextStyle` | full TextStyle object |
| `centerTitle` | `centerTitle` | bool |
| `leading` | `leading` | iconButton · backButton · closeButton · text |
| `automaticallyImplyLeading` | `automaticallyImplyLeading` | bool |
| `leadingWidth` | `leadingWidth` | double |
| `actions` | `actions` | iconButton (+ badge) · textButton · divider |
| `actionsIconTheme` | `actionsIconTheme` | IconThemeData |
| `actionsPadding` | `actionsPadding` | all · symmetric · directional |
| `flexibleSpace` | `flexibleSpace` | linear gradient · radial gradient · solid color |
| `bottom` | `bottom` | full TabBar (scrollable · indicator · label styles · alignment) |
| `bottomOpacity` | `bottomOpacity` | double |
| `backgroundColor` | `backgroundColor` | hex color |
| `foregroundColor` | `foregroundColor` | hex color |
| `shadowColor` | `shadowColor` | hex color |
| `surfaceTintColor` | `surfaceTintColor` | hex color |
| `elevation` | `elevation` | double |
| `scrolledUnderElevation` | `scrolledUnderElevation` | double |
| `iconTheme` | `iconTheme` | IconThemeData |
| `shape` | `shape` | roundedRectangle · stadium · circle |
| `clipBehavior` | `clipBehavior` | none · hardEdge · antiAlias · antiAliasWithSaveLayer |
| `toolbarHeight` | `toolbarHeight` | double |
| `toolbarOpacity` | `toolbarOpacity` | double |
| `toolbarTextStyle` | `toolbarTextStyle` | full TextStyle object |
| `titleSpacing` | `titleSpacing` | double |
| `primary` | `primary` | bool |
| `forceMaterialTransparency` | `forceMaterialTransparency` | bool |
| `excludeHeaderSemantics` | `excludeHeaderSemantics` | bool |
| `useDefaultSemanticsOrder` | `useDefaultSemanticsOrder` | bool |
| `animateColor` | `animateColor` | bool |

### Not Applicable / Skipped (4 / 34)

| AppBar param | Reason |
|---|---|
| `key` | Internal Flutter widget key — not JSON-serializable |
| `notificationPredicate` | Function type — not JSON-serializable |
| `systemOverlayStyle` | macOS desktop ignores status bar style; no-op |
| `automaticallyImplyActions` | Not present in current Flutter stable |

### AppBar Enhancements

| Feature | Status |
|---|---|
| 200+ icon names | ✅ Done |
| Badge overlay on action iconButtons | ✅ Done |
| Linear + radial gradient flexibleSpace | ✅ Done |
| TabBar — icon-only / label-only / icon+label | ✅ Done |
| TabBar — scrollable, indicator size, alignment | ✅ Done |
| Per-tab iconSize override | ✅ Done |
| PopupMenuButton as action item type | 📋 Planned |
| Custom TabBar indicator (box, circle, dot) | 📋 Planned |
| Badge on leading icon | 📋 Planned |

---

## ✅ Frontend — SliverAppBar (COMPLETE)

File: `lib/frontend/features/appbar/sliver_appbar_builder.dart`
Top-level JSON key: `"sliverAppBar": { ... }` — presence switches body to `CustomScrollView` mode automatically.

### SliverAppBar JSON keys

| Key | Type | Default | Description |
|---|---|---|---|
| `title` | string | — | Toolbar title |
| `centerTitle` | bool | — | Center the title |
| `pinned` | bool | `false` | Keep bar visible when scrolled |
| `floating` | bool | `false` | Reappear on scroll up |
| `snap` | bool | `false` | Snap fully open (requires floating) |
| `stretch` | bool | `false` | Stretch beyond expandedHeight on overscroll |
| `stretchTriggerOffset` | double | `100` | Overscroll distance to trigger stretch |
| `forceElevated` | bool | `false` | Show shadow even when content is under |
| `expandedHeight` | double | — | Max height when fully expanded |
| `collapsedHeight` | double | — | Min height when collapsed |
| `toolbarHeight` | double | `56` | Toolbar row height |
| `titleSpacing` | double | — | Horizontal space around title |
| `leadingWidth` | double | — | Width of leading widget |
| `elevation` / `scrolledUnderElevation` | double | — | Shadow depth |
| `backgroundColor` / `foregroundColor` | hex | — | Bar colors |
| `shadowColor` / `surfaceTintColor` | hex | — | Shadow and tint |
| `titleTextStyle` / `toolbarTextStyle` | TextStyle | — | Text styles |
| `iconTheme` / `actionsIconTheme` | IconThemeData | — | Icon styles |
| `shape` | ShapeBorder | — | roundedRectangle · stadium · circle |
| `leading` | object | — | Same as AppBar leading |
| `actions` | array | — | Same as AppBar actions |
| `bottom` | object | — | Same as AppBar bottom (TabBar) |
| `primary` / `automaticallyImplyLeading` | bool | `true` | Standard flags |

### FlexibleSpaceBar (`"flexibleSpace"` inside sliverAppBar)

| Key | Type | Default | Description |
|---|---|---|---|
| `title` | string | — | Title shown when collapsed |
| `titleStyle` | TextStyle | — | Style for the FlexibleSpaceBar title |
| `centerTitle` | bool | `true` | Center the collapsed title |
| `collapseMode` | string | `parallax` | `parallax` · `pin` · `none` |
| `stretchModes` | array | `["zoomBackground"]` | `zoomBackground` · `blurBackground` · `fadeTitle` |
| `background` | object | — | Same shape as AppBar `flexibleSpace` (gradient or color) |

---

## ✅ Frontend — Scaffold Widgets (COMPLETE)

Scaffold-level widgets wired in `lib/frontend/renderer/rendered_screen.dart`.

| JSON key | Flutter widget | File | Notes |
|---|---|---|---|
| `"floatingActionButton"` | `FloatingActionButton` | `features/fab/fab_builder.dart` | regular · extended · small · large; 9 location values |
| `"navigationRail"` | `NavigationRail` | `features/navigation_rail/navigation_rail_builder.dart` | wraps body in Row; live index switching via setState |
| `"drawer"` | `Drawer` | `features/drawer/drawer_builder.dart` | userAccount · basic · custom header; tile · divider · widget items |
| `"bottomNavigationBar"` | `BottomNavigationBar` | `features/bottom_nav/bottom_nav_builder.dart` | fixed · shifting; live tab switching via setState |
| `"app"` (theme) | `Theme` / `ThemeData` | `features/app_theme/app_theme_builder.dart` | seedColor · brightness · fontFamily · full colorScheme override |

### NavigationRail JSON keys (`"navigationRail"` key)

| Key | Type | Default | Description |
|---|---|---|---|
| `destinations` | array | — | Rail items (see below) |
| `selectedIndex` | int | `0` | Initial selected index |
| `labelType` | `none` · `selected` · `all` | `selected` | When to show labels |
| `extended` | bool | `false` | Wide rail — labels beside icons (overrides labelType) |
| `showDivider` | bool | `true` | `VerticalDivider` between rail and body |
| `backgroundColor` | hex | — | Rail background |
| `elevation` | double | — | Rail shadow |
| `groupAlignment` | double | — | `-1.0` (top) to `1.0` (bottom) |
| `minWidth` | double | — | Compact rail width |
| `minExtendedWidth` | double | — | Extended rail width |
| `indicatorColor` | hex | — | Selected item indicator fill |
| `indicatorShape` | shape object | — | Indicator shape |
| `selectedIconTheme` / `unselectedIconTheme` | IconThemeData | — | Icon styles |
| `selectedLabelStyle` / `unselectedLabelStyle` | TextStyle | — | Label styles |
| `useIndicator` | bool | — | Force indicator on/off |
| `leading` / `trailing` | widget object | — | Widgets above/below destinations |

**Destination item keys:**

| Key | Type | Description |
|---|---|---|
| `icon` | icon name | Default icon |
| `selectedIcon` | icon name | Icon when selected (optional) |
| `label` | string | Destination label |
| `padding` | EdgeInsets | Item padding |
| `disabled` | bool | Disable this destination |

### FloatingActionButton JSON keys

| Key | Values / Type | Default |
|---|---|---|
| `icon` | icon name | — |
| `label` | string (makes it extended) | — |
| `variant` | `regular` · `extended` · `small` · `large` | `regular` |
| `location` | `endFloat` · `centerFloat` · `endDocked` · `centerDocked` · `startFloat` · `startTop` · `endTop` · `miniStartTop` · `miniEndTop` | `endFloat` |
| `backgroundColor` / `foregroundColor` | hex | — |
| `elevation` | double | — |
| `tooltip` | string | — |

### Drawer JSON keys

| Key | Description |
|---|---|
| `backgroundColor` | hex |
| `width` | double |
| `header.type` | `userAccount` · `basic` · `custom` |
| `header.accountName` / `accountEmail` | strings (userAccount type) |
| `header.avatar` | `backgroundColor`, `initials`, `initialsStyle`, `src` (network image) |
| `header.child` | any body widget (basic / custom type) |
| `items[].type` | `tile` · `divider` · `widget` |
| `items[].icon` / `trailingIcon` | icon names |
| `items[].title` / `subtitle` | strings |
| `items[].titleStyle` / `subtitleStyle` | TextStyle objects |
| `items[].selected` / `selectedColor` / `selectedTileColor` | bool / hex |
| `items[].dense` / `enabled` | bool |

### BottomNavigationBar JSON keys

| Key | Values / Type | Default |
|---|---|---|
| `currentIndex` | int | `0` |
| `type` | `fixed` · `shifting` | `fixed` |
| `backgroundColor` / `selectedItemColor` / `unselectedItemColor` | hex | — |
| `elevation` / `iconSize` | double | — |
| `showSelectedLabels` / `showUnselectedLabels` | bool | `true` |
| `selectedFontSize` / `unselectedFontSize` | double | 14 / 12 |
| `selectedLabelStyle` / `unselectedLabelStyle` | TextStyle object | — |
| `items[].icon` / `activeIcon` | icon names | — |
| `items[].label` / `tooltip` | strings | — |
| `items[].backgroundColor` | hex (shifting mode) | — |

### App Theme JSON keys (`"app"` key)

| Key | Values / Type | Default |
|---|---|---|
| `seedColor` | hex | `#808080` (grey) |
| `brightness` | `dark` · `light` | `dark` |
| `fontFamily` | string | system default |
| `useMaterial3` | bool | `true` |
| `backgroundColor` | hex | `#000000` |
| `colorScheme.primary` / `onPrimary` | hex | derived from seedColor |
| `colorScheme.secondary` / `onSecondary` | hex | derived from seedColor |
| `colorScheme.surface` / `onSurface` | hex | derived from seedColor |
| `colorScheme.error` / `onError` | hex | derived from seedColor |
| `colorScheme.outline` / `shadow` | hex | derived from seedColor |
| `colorScheme.*Container` / `on*Container` | hex | derived from seedColor |
| `colorScheme.tertiary` / `onTertiary` | hex | derived from seedColor |

---

## ✅ Frontend — Body Widgets

Recursive widget dispatcher in `lib/frontend/features/body/body_builder.dart`.
Top-level JSON key: `"body"` — any widget can be the root. Widgets nest arbitrarily via `"child"` / `"children"`.

### Implemented widgets

| JSON `"type"` | Flutter widget | Key JSON params |
|---|---|---|
| `text` | `Text` | `value`, `style` (full TextStyle), `textAlign`, `maxLines`, `overflow`, `softWrap` |
| `container` | `Container` | `color`, `width`, `height`, `padding`, `margin`, `alignment`, `clipBehavior`, `decoration`, `child` |
| `column` | `Column` | `mainAxisAlignment`, `crossAxisAlignment`, `mainAxisSize`, `padding`, `scrollable`, `children` |
| `row` | `Row` | `mainAxisAlignment`, `crossAxisAlignment`, `mainAxisSize`, `padding`, `scrollable`, `children` |
| `expanded` | `Expanded` | `flex`, `child` |
| `icon` | `Icon` | `icon` (name from icon reference), `color`, `size` |
| `image` | `Image` | `src`, `sourceType` (network/asset/file), `fit`, `width`, `height`, `alignment`, `opacity`, `color`, `borderRadius`, `circle` |
| `listView` | `ListView` | `children`, `padding`, `itemSpacing`, `scrollDirection`, `reverse`, `shrinkWrap` |
| `gridView` | `GridView` | `children`, `crossAxisCount`, `maxCrossAxisExtent`, `mainAxisSpacing`, `crossAxisSpacing`, `childAspectRatio`, `mainAxisExtent`, `padding`, `scrollDirection`, `reverse`, `shrinkWrap` |
| `button` | `ElevatedButton` / `TextButton` / `OutlinedButton` / `FilledButton` / `IconButton` | `variant`, `label`, `icon`, `action`, `style`, `disabled`, `tooltip` |
| `card` | `Card` | `variant`, `color`, `elevation`, `margin`, `padding`, `borderRadius`, `borderColor`, `shadowColor`, `surfaceTintColor`, `clipBehavior`, `child` |
| `animatedContainer` | `AnimatedContainer` | `duration` (ms), `curve`, `width`, `height`, `color`, `decoration`, `padding`, `margin`, `alignment`, `clipBehavior`, `child` |
| `animatedOpacity` | `AnimatedOpacity` | `opacity`, `duration` (ms), `curve`, `child` |
| `animatedSwitcher` | `AnimatedSwitcher` | `child`, `duration` (ms), `reverseDuration`, `transition`, `switchInCurve`, `switchOutCurve`, `alignment` |
| `animatedSize` | `AnimatedSize` | `duration` (ms), `reverseDuration`, `curve`, `alignment`, `clipBehavior`, `child` |
| `richText` | `RichText` + `TextSpan` | `spans` array, `style` (base), `textAlign`, `maxLines`, `overflow`, `softWrap`; each span: `text`, `style`, `action` (dispatched on tap via `TapGestureRecognizer`), `spans` (nested children) |
| `selectionArea` | `SelectionArea` | `child` — wraps any widget tree to make all text within it natively selectable |
| `markdown` | custom renderer | `value` (Markdown string), `color`, `fontSize`, `lineHeight`, `blockSpacing`, `itemSpacing`, `h1Size`–`h6Size`, `codeColor`, `codeBackground`, `linkColor`, `quoteBorderColor`, `quoteColor`, `linkStateKey`, `onLinkTap` (action); supports headings · bold · italic · bold+italic · inline code · fenced code blocks · blockquotes · bullet lists · ordered lists · strikethrough · links · horizontal rules |
| `customPaint` | `CustomPaint` + `_JsonPainter` | `width`, `height`, `child`, `operations` array — ops: `save`·`restore`·`translate`·`rotate`·`scale`·`clipRect`·`clipRRect`·`line`·`rect`·`roundRect`·`circle`·`oval`·`arc`·`path`·`text`·`points`·`color` |
| `filePicker` | `ElevatedButton` + osascript | `label`, `icon`, `variant`, `stateKey`, `value`, `allowedTypes`, `allowMultiple`, `selectFolder`, `showPath`, `pathStyle`, `buttonStyle`, `enabled`, `onSelected` (action) |
| `colorPicker` | custom swatch grid | `value`, `stateKey`, `colors`, `size`, `spacing`, `shape` (`circle`·`square`), `showHexInput`, `selectedBorderColor`, `selectedBorderWidth`, `checkColor`, `showCheck`, `onChanged` (action) |
| `stepper` | `Stepper` | `steps` (`title`·`subtitle`·`content`·`isActive`·`state`·`stepStyle`), `currentStep`, `stateKey`, `showControls`, `continueText`, `cancelText`, `connectorColor`, `connectorThickness`, `elevation`, `margin`, `physics`, `onStepTapped`·`onStepContinue`·`onStepCancel` (actions); always vertical — `type:"horizontal"` clashes with the widget `type` key |
| `expansionTile` | `ExpansionTile` | `title`, `subtitle`, `leading`, `trailing`, `children`, `initiallyExpanded`, `stateKey`, `maintainState`, `backgroundColor`, `collapsedBackgroundColor`, `textColor`, `collapsedTextColor`, `iconColor`, `collapsedIconColor`, `tilePadding`, `childrenPadding`, `expandedAlignment`, `expandedCrossAxisAlignment`, `controlAffinity`, `shape`, `collapsedShape`, `showTrailingIcon`, `dense`, `onExpansionChanged` (action) |
| `pageView` | `PageView` | `children`, `initialPage`, `stateKey`, `viewportFraction`, `scrollDirection`, `reverse`, `pageSnapping`, `padEnds`, `physics`, `keepPage`, `animatePageChange`, `onPageChanged` (action) |
| `tabBar` | `DefaultTabController` + `TabBar` + `TabBarView` | `tabs` (`label`·`icon`·`child`·`height`), `initialIndex`, `isScrollable`, `labelColor`, `unselectedLabelColor`, `labelStyle`, `unselectedLabelStyle`, `indicatorColor`, `indicatorWeight`, `indicatorPadding`, `dividerColor`, `backgroundColor`, `tabPadding`, `tabAlignment`, `physics` |
| `popupMenu` | `PopupMenuButton` | `items` (`value`·`label`·`icon`·`enabled`·`type:divider`), `value`, `stateKey`, `icon`, `child`, `onSelected`, `onCanceled`, `tooltip`, `color`, `elevation`, `borderRadius`, `shape`, `position`, `offset`, `enabled` |
| `inkWell` | `InkWell` | `onTap`, `onDoubleTap`, `onLongPress`, `onSecondaryTap`, `splashColor`, `highlightColor`, `hoverColor`, `focusColor`, `borderRadius`, `shape`, `enableFeedback`, `child` |
| `gestureDetector` | `GestureDetector` | `onTap`, `onDoubleTap`, `onLongPress`, `onSecondaryTap`, `onMiddleClick`, `behavior`, `child` |
| `aspectRatio` | `AspectRatio` | `ratio` (double or `"16/9"` string), `child` |
| `fittedBox` | `FittedBox` | `fit`, `alignment`, `clipBehavior`, `child` |
| `tooltip` | `Tooltip` | `message`, `preferBelow`, `verticalOffset`, `waitDuration` (ms), `showDuration` (ms), `textStyle`, `textAlign`, `backgroundColor`, `borderRadius`, `padding`, `margin`, `child` |
| `listTile` | `ListTile` | `title`, `subtitle`, `leading`, `trailing`, `onTap`, `onLongPress`, `selected`, `enabled`, `dense`, `isThreeLine`, `tileColor`, `selectedTileColor`, `selectedColor`, `iconColor`, `textColor`, `titleStyle`, `subtitleStyle`, `contentPadding`, `shape` |
| `dropdown` | `DropdownButton` | `value`, `stateKey`, `items` (`value`·`label`·`icon`), `hint`, `disabledHint`, `enabled`, `isExpanded`, `isDense`, `dropdownColor`, `iconColor`, `iconSize`, `elevation`, `borderRadius`, `underline`, `style`, `padding`, `decoration`, `onChanged` (action) |
| `radio` | `Radio` | `value`, `groupValue`, `stateKey`, `label`, `labelStyle`, `enabled`, `toggleable`, `activeColor`, `fillColor`, `onChanged` (action) |
| `checkbox` | `Checkbox` | `value`, `stateKey`, `tristate`, `label`, `labelStyle`, `enabled`, `activeColor`, `checkColor`, `fillColor`, `borderColor`, `borderWidth`, `borderRadius`, `isError`, `onChanged` (action) |
| `slider` | `Slider` | `value`, `stateKey`, `min`, `max`, `divisions`, `label`, `activeColor`, `inactiveColor`, `thumbColor`, `enabled`, `onChanged` (action), `onChangeEnd` (action) |
| `switch` | `Switch` | `value`, `stateKey`, `enabled`, `activeColor`, `activeTrackColor`, `inactiveThumbColor`, `inactiveTrackColor`, `trackOutlineColor`, `onChanged` (action) |
| `textField` | `TextField` | `value`, `stateKey`, `hint`, `label`, `helperText`, `errorText`, `prefixIcon`, `suffixIcon`, `prefixText`, `suffixText`, `obscureText`, `readOnly`, `enabled`, `autofocus`, `maxLines`, `minLines`, `maxLength`, `keyboardType`, `textAlign`, `style`, `onChanged` (action), `onSubmitted` (action), `decoration` object |
| `badge` | `Badge` | `label`, `count`, `backgroundColor`, `textColor`, `textStyle`, `alignment`, `offset` (`{x,y}`), `isLabelVisible`, `child` |
| `progressIndicator` | `CircularProgressIndicator` / `LinearProgressIndicator` | `variant` (`circular`·`linear`), `value` (null=indeterminate), `color`, `backgroundColor`, `strokeWidth`, `strokeAlign`, `size`, `minHeight`, `borderRadius`, `width` |
| `chip` | `ActionChip` / `FilterChip` / `InputChip` | `variant`, `label`, `icon`, `selected`, `action`, `deleteAction`, `deleteIcon`, `disabled`, `tooltip`, `backgroundColor`, `selectedColor`, `labelStyle`, `padding`, `labelPadding`, `elevation`, `borderRadius`, `borderColor`, `showCheckmark` |
| `wrap` | `Wrap` | `direction`, `alignment`, `runAlignment`, `crossAxisAlignment`, `spacing`, `runSpacing`, `children` |
| `stack` | `Stack` | `alignment`, `fit` (`loose`·`expand`·`passthrough`), `clipBehavior`, `children` |
| `positioned` | `Positioned` | `left`, `top`, `right`, `bottom`, `width`, `height`, `child` |
| `divider` | `Divider` | `color`, `thickness`, `height`, `indent`, `endIndent` |
| `verticalDivider` | `VerticalDivider` | `color`, `thickness`, `width`, `indent`, `endIndent` |
| `spacer` | `Spacer` | `flex` |
| `sizedBox` | `SizedBox` | `width`, `height`, `child` |

### Container `"decoration"` object

| Key | Type | Description |
|---|---|---|
| `color` | hex | Background color |
| `borderRadius` | double | Uniform corner radius |
| `borderRadiusOnly` | object | `topLeft` · `topRight` · `bottomLeft` · `bottomRight` |
| `borderColor` | hex | Border color |
| `borderWidth` | double | Border width (default 1) |
| `boxShadow` | array | `color`, `blurRadius`, `spreadRadius`, `offset: [x, y]` |
| `gradient` | object | `type` (linear/radial), `colors`, `stops`, `begin`/`end` (alignment names) |
| `shape` | string | `rectangle` (default) · `circle` |

### Alignment values
`topLeft` · `topCenter` · `topRight` · `centerLeft` · `center` · `centerRight` · `bottomLeft` · `bottomCenter` · `bottomRight`

### mainAxisAlignment values
`start` · `end` · `center` · `spaceBetween` · `spaceAround` · `spaceEvenly`

### crossAxisAlignment values
`start` · `end` · `center` · `stretch` · `baseline`

### TextField `"decoration"` object (or inline on the widget)

| Key | Type | Description |
|---|---|---|
| `hint` | string | Placeholder text |
| `label` | string | Floating label |
| `helperText` / `errorText` / `counterText` | string | Below-field text |
| `prefixText` / `suffixText` | string | Inline text before/after input |
| `prefixIcon` / `suffixIcon` | icon name | Leading/trailing icons |
| `hintStyle` / `labelStyle` / `helperStyle` / `errorStyle` | TextStyle | Text styles |
| `border` | `underline` (default) · `outline` · `none` | Border shape |
| `borderRadius` | double | Corner radius (outline/underline) |
| `borderWidth` | double | Border line width |
| `borderColor` | hex | Enabled border color |
| `focusedBorderColor` | hex | Focused border color |
| `errorBorderColor` | hex | Error border color |
| `disabledBorderColor` | hex | Disabled border color |
| `fillColor` | hex | Background fill color |
| `filled` | bool | Enable fill (auto-true when fillColor set) |
| `contentPadding` | EdgeInsets | Inner padding |
| `dense` | bool | Reduce vertical height |

### `keyboardType` values
`text` · `number` · `email` · `phone` · `multiline` · `url` · `datetime`

### Button JSON keys

| Key | Type | Default | Description |
|---|---|---|---|
| `variant` | string | `elevated` | `elevated` · `text` · `outlined` · `filled` · `icon` |
| `label` | string | `""` | Button label text |
| `icon` | string | — | Icon name (optional; creates `.icon` constructor variant) |
| `disabled` | bool | `false` | Render as disabled (no onPressed) |
| `tooltip` | string | — | Tooltip (icon variant) |
| `action` | object | — | Action fired on press (see Action system below) |
| `style.backgroundColor` | hex | — | Button background |
| `style.foregroundColor` | hex | — | Text + icon color |
| `style.overlayColor` | hex | — | Ripple / hover color |
| `style.elevation` | double | — | Shadow depth |
| `style.padding` | EdgeInsets | — | Inner padding |
| `style.borderRadius` | double | — | Corner radius |
| `style.borderColor` / `borderWidth` | hex / double | — | Button border |
| `style.textStyle` | TextStyle | — | Label text style |
| `style.fixedSize` | `{ width, height }` | — | Fixed button dimensions |
| `style.iconSize` | double | — | Icon size (icon variant only) |

### Action system (`"action"` key on button)

Actions are dispatched via `ActionDispatcher` — an InheritedWidget wired in `RenderedScreen`.

| Action type | JSON shape | Effect |
|---|---|---|
| `setState` | `{ "type": "setState", "set": { "key": "value" } }` | Batch-update state variables |
| `socketSend` | `{ "type": "socketSend", "id": "sock_id", "message": "hello" }` | Send string to a socket |
| `httpTrigger` | `{ "type": "httpTrigger", "id": "http_id" }` | Manually fire an HTTP endpoint |
| `showSnackBar` | see below | Show a SnackBar via ScaffoldMessenger |
| `hideSnackBar` | `{ "type": "hideSnackBar" }` | Dismiss the current SnackBar |
| `showDialog` | see below | Show a modal dialog |
| `closeDialog` | `{ "type": "closeDialog" }` | Pop the top-most dialog |
| `showBottomSheet` | see below | Show a modal or persistent bottom sheet |
| `closeBottomSheet` | `{ "type": "closeBottomSheet" }` | Dismiss the bottom sheet |
| `showDatePicker` | see below | Show the Material date picker dialog |
| `showTimePicker` | see below | Show the Material time picker dialog |
| `showColorPicker` | see below | Show color swatch picker in a dialog |
| `showFilePicker` | `{ "type": "showFilePicker", "stateKey": "...", "allowedTypes": [...] }` | Open macOS file chooser via osascript |

### `showColorPicker` action keys

| Key | Type | Description |
|---|---|---|
| `stateKey` | string | State variable to write the selected hex color into |
| `value` | hex string | Pre-selected color (supports `{{template}}`) |
| `title` | string | Dialog title |
| `colors` | array of hex | Custom swatch list — 20 Material defaults if omitted |
| `size` | double | Swatch size — default `32` |
| `spacing` | double | Gap between swatches — default `8` |
| `shape` | `circle` (default) · `square` | Swatch shape |
| `showHexInput` | bool | Show hex text input below swatches — default `true` |
| `selectedBorderColor` | hex | Border on selected swatch — default white |
| `borderRadius` | double | Dialog corner radius — default `16` |
| `backgroundColor` | hex | Dialog background |
| `closeText` | string | Done button label — default `"Done"` |
| `barrierDismissible` | bool | Tap outside to close — default `true` |
| `onSelected` | action | Dispatched after any swatch or hex input selection |

### `showDatePicker` action keys

| Key | Type | Description |
|---|---|---|
| `stateKey` | string | State variable to write the selected date into |
| `initialDate` | string | `"yyyy-MM-dd"` or `"today"` — default today |
| `firstDate` | string | Earliest selectable date — default `"1900-01-01"` |
| `lastDate` | string | Latest selectable date — default `"2100-12-31"` |
| `format` | string | Output format tokens: `yyyy` `MM` `dd` `yy` — default `"yyyy-MM-dd"` |
| `initialDatePickerMode` | `day` (default) · `year` | Opens on day or year grid |
| `initialEntryMode` | `calendar` (default) · `input` | Calendar or text-input mode |
| `helpText` / `cancelText` / `confirmText` | string | Dialog button / header labels |
| `fieldHintText` / `fieldLabelText` | string | Input-mode field labels |
| `barrierDismissible` | bool | Tap outside to close — default `true` |
| `barrierColor` | hex | Scrim color |
| `onSelected` | action | Dispatched after a date is confirmed |

### `showTimePicker` action keys

| Key | Type | Description |
|---|---|---|
| `stateKey` | string | State variable to write the selected time into |
| `initialTime` | string | `"HH:mm"` — default `"00:00"` |
| `use24Hour` | bool | Write as `"HH:mm"` (true, default) or locale `AM/PM` string |
| `initialEntryMode` | `dial` (default) · `input` | Clock dial or text-input mode |
| `helpText` / `cancelText` / `confirmText` | string | Dialog labels |
| `barrierDismissible` | bool | Tap outside to close — default `true` |
| `barrierColor` | hex | Scrim color |
| `onSelected` | action | Dispatched after a time is confirmed |

### `showBottomSheet` action keys

| Key | Type | Description |
|---|---|---|
| `content` | widget object | Sheet body — any widget tree |
| `modal` | bool | `true` (default) = modal; `false` = persistent |
| `borderRadius` | double | Top corner radius |
| `backgroundColor` | hex | Sheet background |
| `elevation` | double | Shadow depth |
| `enableDrag` | bool | Swipe-to-dismiss — default `true` |
| `isDismissible` | bool | Tap barrier to dismiss (modal only) — default `true` |
| `isScrollControlled` | bool | Allow full-height sheet — default `false` |
| `showDragHandle` | bool | Show drag indicator pill — default `false` |
| `useSafeArea` | bool | Avoid system UI areas — default `false` |
| `barrierColor` | hex | Scrim color (modal only) |
| `maxHeight` | double | Constrain sheet height |

### `showDialog` action keys

| Key | Type | Description |
|---|---|---|
| `variant` | `alert` (default) · `simple` · `custom` | Dialog type |
| `title` | string | Dialog title text |
| `titleStyle` | TextStyle | Title text style |
| `message` | string | Body text (`alert` only; supports `{{template}}`) |
| `messageStyle` | TextStyle | Message text style |
| `content` | widget object | Arbitrary body widget (`alert` / `custom`) |
| `options` | array | `simple` variant list — each has `label` or `child` + `action` |
| `actions` | array | Bottom buttons — each has `label`, `labelStyle`, `action`, `autoClose` |
| `barrierDismissible` | bool | Tap outside to close — default `true` |
| `barrierColor` | hex | Scrim color |
| `backgroundColor` | hex | Dialog surface color |
| `elevation` | double | Shadow depth |
| `borderRadius` | double | Corner radius |
| `scrollable` | bool | Scrollable content (`alert` only) |
| `actionsAlignment` | mainAxisAlignment value | Button row alignment |
| `contentPadding` / `insetPadding` | EdgeInsets | Content / screen-edge padding |

Action buttons auto-close the dialog on press unless `"autoClose": false` or the action is itself a `showDialog`.

### `showSnackBar` action keys

| Key | Type | Description |
|---|---|---|
| `message` | string | SnackBar body text (supports `{{template}}`) |
| `duration` | int (ms) | Display duration — default `4000` |
| `behavior` | `floating` (default) · `fixed` | Position relative to scaffold |
| `backgroundColor` | hex | Background color |
| `textStyle` | TextStyle | Message text style |
| `elevation` | double | Shadow depth |
| `width` | double | Fixed width (floating only) |
| `margin` | EdgeInsets | Outer margin (floating only) |
| `padding` | EdgeInsets | Inner content padding |
| `borderRadius` | double | Corner radius |
| `dismissDirection` | `down` (default) · `none` | Swipe-to-dismiss direction |
| `action.label` | string | SnackBar action button label |
| `action.textColor` | hex | Action button text color |
| `action.backgroundColor` | hex | Action button background |
| `action.action` | action object | Dispatched when action button is tapped |

### Animation `"curve"` values
`linear` · `ease` · `easeIn` · `easeOut` · `easeInOut` · `easeInBack` · `easeOutBack` · `easeInOutBack` · `bounceIn` · `bounceOut` · `bounceInOut` · `elasticIn` · `elasticOut` · `fastOutSlowIn` · `slowMiddle` · `decelerate`

### `animatedSwitcher` `"transition"` values
`fade` (default) · `scale` · `slideLeft` · `slideRight` · `slideUp` · `slideDown` · `rotation`

### image `"fit"` values
`cover` · `contain` · `fill` · `fitWidth` · `fitHeight` · `none` · `scaleDown`

### text `"overflow"` values
`ellipsis` · `clip` · `fade` · `visible`

---

## ✅ Backend — Sockets (COMPLETE)

All socket types in `lib/backend/sockets/`, managed by `SocketService`.
Top-level JSON key: `"sockets": [...]`

### TCP

| Role | JSON `"role"` | File | Status |
|---|---|---|---|
| Client (with auto-reconnect) | `"client"` | `sockets/tcp/tcp_client.dart` | ✅ Done |
| Server (multi-client) | `"server"` | `sockets/tcp/tcp_server.dart` | ✅ Done |

**TCP client JSON keys:**

| Key | Type | Default | Description |
|---|---|---|---|
| `host` | string | `"127.0.0.1"` | Server address |
| `port` | int | — | Server port |
| `reconnect` | bool | `true` | Auto-reconnect on disconnect |
| `reconnectDelay` | int | `3` | Seconds between retries |
| `autoStart` | bool | `true` | Connect on app load |

**TCP server JSON keys:**

| Key | Type | Default | Description |
|---|---|---|---|
| `port` | int | — | Listen port |
| `bindAddress` | string | `"0.0.0.0"` | Bind address |
| `autoStart` | bool | `true` | Start on app load |

### UDP

| Role | JSON `"role"` | File | Status |
|---|---|---|---|
| Unicast transmitter | `"transmitter"` | `sockets/udp/udp_transmitter.dart` | ✅ Done |
| Unicast receiver | `"receiver"` | `sockets/udp/udp_receiver.dart` | ✅ Done |
| Multicast transmitter | `"multicastTransmitter"` | `sockets/udp/udp_multicast_transmitter.dart` | ✅ Done |
| Multicast receiver | `"multicastReceiver"` | `sockets/udp/udp_multicast_receiver.dart` | ✅ Done |

**UDP transmitter JSON keys:**

| Key | Type | Default | Description |
|---|---|---|---|
| `host` | string | `"127.0.0.1"` | Target address |
| `port` | int | — | Target port |
| `ttl` | int | `1` | Packet time-to-live |
| `broadcast` | bool | `false` | Enable IPv4 broadcast |
| `autoStart` | bool | `true` | Bind on app load |

**UDP receiver JSON keys:**

| Key | Type | Default | Description |
|---|---|---|---|
| `port` | int | — | Bind port |
| `bindAddress` | string | `"0.0.0.0"` | Bind address |
| `autoStart` | bool | `true` | Start on app load |

**UDP multicast transmitter JSON keys:**

| Key | Type | Default | Description |
|---|---|---|---|
| `multicastGroup` | string | — | Group IP (e.g. `"239.255.0.1"`) |
| `port` | int | — | Destination port |
| `interface` | string | `"0.0.0.0"` | Outgoing network interface |
| `ttl` | int | `1` | Multicast hop limit |
| `multicastLoopback` | bool | `false` | Receive own packets locally |
| `autoStart` | bool | `true` | Start on app load |

**UDP multicast receiver JSON keys:**

| Key | Type | Default | Description |
|---|---|---|---|
| `multicastGroup` | string | — | Group IP to join |
| `port` | int | — | Listen port |
| `interface` | string | `"0.0.0.0"` | Interface to join group on |
| `multicastLoopback` | bool | `false` | Receive own packets locally |
| `autoStart` | bool | `true` | Start on app load |

### Socket Events (stream via `SocketService.events`)

| Event type | Emitted by |
|---|---|
| `connecting` | TCP client — attempting connection |
| `connected` | TCP client/server, UDP sockets — ready |
| `disconnected` | TCP client — connection lost |
| `reconnecting` | TCP client — waiting before retry |
| `stopped` | Any — cleanly shut down |
| `clientConnected` | TCP server — new client accepted |
| `clientDisconnected` | TCP server — client dropped |
| `message` | Any receiver — data arrived |
| `error` | Any — exception detail |

### Socket API (from Dart)

```dart
socketService.send('my_id', 'hello');                        // string to any writable socket
socketService.sendBytes('my_id', bytes);                     // raw bytes
socketService.sendToClient('server_id', 'host:port', 'hi'); // targeted TCP server → client
socketService.tcpClientCount('server_id');                   // connected client count
socketService.events.listen((e) { ... });                    // all events
```

---

## 📋 Frontend — Planned

| Feature | Area | Priority |
|---|---|---|
| PopupMenuButton as AppBar action type | AppBar | Medium |
| Custom TabBar indicator (box · circle · dot) | AppBar | Low |
| Badge on AppBar leading icon | AppBar | Low |
| `endDrawer` support | Scaffold | Low |

---

## ✅ Reactive State — Backend → Frontend Binding (COMPLETE)

Full design documented in `ARCHITECTURE.md`.

| File | Role |
|---|---|
| `lib/backend/state/state_store.dart` | Named variables + broadcast stream |
| `lib/backend/state/binding_processor.dart` | Merged socket + HTTP event stream → StateStore writes |
| `lib/frontend/parser/template_resolver.dart` | `{{var}}` substitution in body JSON |
| `lib/frontend/renderer/rendered_screen.dart` | StreamBuilder wired to StateStore |

### Bind forms supported by design

| Form | JSON shape | Use case |
|---|---|---|
| Raw write | `"onMessage": "var_name"` | Store raw message string |
| Fixed write | `"onConnect": { "k": "v", … }` | Set fixed values on lifecycle events |
| JSON parse | `"onMessage": { "parse": "json", "map": { "var": "field" } }` | Extract fields from JSON messages |
| Template write | `"onMessage": { "write": "var", "prefix": "…", "suffix": "…" }` | Format message with prefix/suffix |

### Template syntax (in `"body"` JSON)

`{{varName}}` in any string value → replaced with `state[varName].toString()` before widgets build.

---

## ✅ Backend — WebSocket (COMPLETE)

File: `lib/backend/sockets/websocket/ws_client.dart`
Managed by `SocketService` — listed in the top-level `"sockets"` array with `"type": "websocket"`.

### WebSocket JSON keys

| Key | Type | Default | Description |
|---|---|---|---|
| `id` | string | — | Unique identifier for bind lookups |
| `type` | `"websocket"` | — | Selects WS client |
| `url` | string | — | Full URL (`ws://…` or `wss://…`); overrides host/port/path |
| `host` | string | `"127.0.0.1"` | Server hostname (used if `url` absent) |
| `port` | int | — | Server port |
| `path` | string | `"/"` | URL path |
| `secure` | bool | `false` | Use `wss://` when `url` absent |
| `headers` | object | `{}` | Extra HTTP upgrade headers |
| `skipCertVerify` | bool | `false` | Accept self-signed TLS certificates |
| `reconnect` | bool | `true` | Auto-reconnect on close/error |
| `reconnectDelay` | int | `3` | Seconds between reconnect attempts |
| `autoStart` | bool | `true` | Connect on app load |

### WebSocket bind events

| Bind key | Fires when |
|---|---|
| `onConnect` | WebSocket handshake complete |
| `onMessage` | Text or binary frame received |
| `onDisconnect` | Connection closed |
| `onReconnecting` | Waiting before next reconnect |
| `onError` | Network error |

---

## ✅ Backend — HTTP (COMPLETE)

File: `lib/backend/http/http_poller.dart`, managed by `lib/backend/services/http_service.dart`.
Top-level JSON key: `"http": [...]` — array of endpoint configs, parallel to `"sockets"`.
Uses `dart:io` HttpClient — no packages.

### HTTP endpoint JSON keys

| Key | Type | Default | Description |
|---|---|---|---|
| `id` | string | — | Unique identifier for bind lookups |
| `method` | string | `"GET"` | `GET` · `POST` · `PUT` · `PATCH` · `DELETE` |
| `url` | string | — | Full request URL |
| `headers` | object | `{}` | Extra request headers |
| `body` | string or object | — | Request body; object → JSON-encoded + `Content-Type: application/json` |
| `autoStart` | bool | `true` | Fire on app load |
| `interval` | int | `0` | Repeat every N seconds; `0` = one-shot |
| `timeout` | int | `10` | Request timeout in seconds |
| `skipCertVerify` | bool | `false` | Accept self-signed TLS certificates |

### HTTP bind events

| Bind key | Fires when |
|---|---|
| `onConnect` | Request is about to be sent (fires each poll cycle) |
| `onMessage` | 2xx response received — body string passed to message handlers |
| `onError` | Network failure, timeout, or non-2xx status code |

### HTTP polling behavior

- `interval: 0` — one-shot on `autoStart`; manually re-triggerable via `HttpService.startById(id)`
- `interval: N` — fires immediately, then repeats every N seconds via `Timer.periodic`
- Overlapping requests are skipped: if a request is still in flight when the next interval fires, that cycle is a no-op

---

## 📋 Backend — Planned

| Feature | Area | Priority |
|---|---|---|
| JSON-over-socket live reload | Dev tooling | Medium |
| Per-socket message framing (newline · length-prefix · JSON) | Sockets | Medium |
| Ping / heartbeat with configurable interval | Sockets | Low |
| TLS / SSL TCP client | Sockets | Low |
| UDP broadcast receive | Sockets | Low |
| WebSocket server | Real-time | Low |

---

## Demo JSON Apps

| File | Features demonstrated |
|---|---|
| `Json Apps/todo_app.json` | AppBar with title, colors, elevation |
| `Json Apps/sockets_demo.json` | All 6 socket types |
| `Json Apps/body_widgets_demo.json` | Column, Row, Text, Container, Expanded, SizedBox |
| `Json Apps/listview_demo.json` | ListView with itemSpacing |
| `Json Apps/gridview_demo.json` | GridView with fixed crossAxisCount |
| `Json Apps/fab_demo.json` | FloatingActionButton (extended) |
| `Json Apps/drawer_demo.json` | Drawer with userAccount header and tiles |
| `Json Apps/bottom_nav_demo.json` | BottomNavigationBar with live tab switching |
| `Json Apps/app_theme_demo.json` | App-level theme, seedColor, colorScheme |
| `Json Apps/sliver_appbar_demo.json` | SliverAppBar with parallax FlexibleSpaceBar |
| `Json Apps/reactive_state_demo.json` | Reactive state: TCP + UDP sockets binding to live UI values |
| `Json Apps/websocket_demo.json` | WebSocket client — JSON feed + raw stream, reactive state binding |
| `Json Apps/http_demo.json` | HTTP GET — one-shot IP info + 30s polling joke API, reactive state binding |
| `Json Apps/kitchen_sink_demo.json` | Comprehensive showcase: every widget type, all action types, reactive state, navigationRail, animations, pickers, customPaint canvas |

---

## Icon Reference (200+ supported)

**Navigation:** `menu` `arrow_back` `arrow_forward` `arrow_back_ios` `close` `home`
`chevron_left` `chevron_right` `expand_more` `expand_less` `first_page` `last_page`

**Actions:** `search` `settings` `more_vert` `more_horiz` `share` `edit` `delete`
`add` `add_circle` `remove` `check` `refresh` `filter_list` `filter_alt` `sort`
`download` `upload` `link` `copy` `undo` `redo` `zoom_in` `zoom_out` `print`
`open_in_new` `fullscreen` `attach_file`

**Communication:** `notifications` `notifications_none` `notifications_active`
`notifications_off` `message` `email` `phone` `chat` `chat_bubble` `send` `inbox` `forum`

**Social:** `person` `person_outline` `person_add` `people` `group` `account_circle`
`favorite` `favorite_border` `star` `star_border` `thumb_up` `thumb_down`

**Media:** `play_arrow` `pause` `stop` `skip_next` `skip_previous` `fast_forward`
`volume_up` `volume_off` `mic` `mic_off` `camera` `camera_alt` `photo` `videocam`
`movie` `music_note` `headphones` `shuffle` `repeat` `loop`

**Files:** `folder` `folder_open` `file_copy` `description` `article` `save`
`cloud` `cloud_upload` `cloud_download` `cloud_done` `archive`

**UI/Status:** `visibility` `visibility_off` `info` `warning` `error` `help`
`lock` `lock_open` `security` `shield` `verified` `lightbulb` `fingerprint`

**Shopping:** `shopping_cart` `shopping_bag` `storefront` `receipt` `payments` `credit_card`

**Analytics:** `dashboard` `analytics` `bar_chart` `pie_chart` `show_chart`
`trending_up` `trending_down` `leaderboard` `insights`

**Location:** `map` `location_on` `my_location` `explore` `navigation` `place`

**Time:** `calendar_today` `calendar_month` `date_range` `schedule` `access_time`
`alarm` `timer` `history` `update`

**Tech:** `qr_code` `dark_mode` `light_mode` `palette` `code` `bug_report` `build`
`tune` `wifi` `bluetooth` `devices` `sync` `power_settings_new` `developer_mode`

**Text format:** `format_bold` `format_italic` `format_underline`
`format_list_bulleted` `format_list_numbered` `format_align_left`
`format_align_center` `format_align_right` `format_size` `translate`
