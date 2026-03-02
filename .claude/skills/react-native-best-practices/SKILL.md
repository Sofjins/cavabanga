# React Native Best Practices - Performance Optimization Skill

Performance optimization guidelines for React Native applications covering FPS, TTI, bundle size, memory leaks, re-renders, and animations.

## When to Use

Apply this skill when:
- Debugging performance issues (jank, frame drops, slow startup)
- Investigating memory leaks
- Optimizing startup time (TTI)
- Reducing bundle size
- Writing native modules
- Profiling React Native apps
- Reviewing React Native code

## Priority Categories

### CRITICAL - FPS & Re-renders
```tsx
// Use React.memo for expensive components
const ExpensiveList = React.memo(({ data }) => (
  <FlatList data={data} renderItem={renderItem} />
));

// Use useCallback for stable references
const handlePress = useCallback(() => {
  // handler logic
}, [dependencies]);

// Use useMemo for expensive computations
const sortedData = useMemo(() =>
  data.sort((a, b) => a.date - b.date),
  [data]
);
```

### CRITICAL - Bundle Size
```bash
# Analyze bundle
npx react-native-bundle-visualizer

# Enable Hermes (android/app/build.gradle)
hermesEnabled=true

# Tree shake unused imports
# Avoid barrel exports (index.ts re-exports)
# Import directly: import { Button } from './Button'
# Not: import { Button } from './components'
```

### HIGH - TTI Optimization
```tsx
// Lazy load screens
const ProfileScreen = React.lazy(() => import('./ProfileScreen'));

// Defer non-critical work
InteractionManager.runAfterInteractions(() => {
  // analytics, prefetching, etc.
});

// Optimize images
import FastImage from 'react-native-fast-image';
<FastImage
  source={{ uri: imageUrl, priority: FastImage.priority.high }}
  resizeMode={FastImage.resizeMode.cover}
/>
```

### HIGH - Native Performance
```tsx
// Use Turbo Modules for new native code
// Avoid bridge overhead with JSI

// Batch state updates
import { unstable_batchedUpdates } from 'react-native';
unstable_batchedUpdates(() => {
  setState1(value1);
  setState2(value2);
});
```

### MEDIUM-HIGH - Memory Management
```tsx
// Clean up subscriptions
useEffect(() => {
  const subscription = eventEmitter.addListener('event', handler);
  return () => subscription.remove();
}, []);

// Avoid memory leaks in async operations
useEffect(() => {
  let isMounted = true;
  fetchData().then(data => {
    if (isMounted) setData(data);
  });
  return () => { isMounted = false; };
}, []);
```

### MEDIUM - Animations
```tsx
// Use Reanimated for 60fps animations
import Animated, {
  useSharedValue,
  useAnimatedStyle,
  withSpring
} from 'react-native-reanimated';

const offset = useSharedValue(0);
const animatedStyle = useAnimatedStyle(() => ({
  transform: [{ translateX: offset.value }],
}));

// Avoid: Animated from 'react-native' for complex animations
// Use native driver when possible
Animated.timing(value, {
  toValue: 1,
  useNativeDriver: true, // Important!
}).start();
```

## Quick Fixes

### FPS Issues
```tsx
// Replace FlatList with FlashList for long lists
import { FlashList } from '@shopify/flash-list';
<FlashList
  data={data}
  renderItem={renderItem}
  estimatedItemSize={100}
/>

// Optimize images
// Use resizeMode="cover" and specify dimensions
// Use react-native-fast-image for caching
```

### Memory Leaks
```tsx
// Always clean up timers
useEffect(() => {
  const timer = setTimeout(callback, 1000);
  return () => clearTimeout(timer);
}, []);

// Remove event listeners
useEffect(() => {
  const listener = AppState.addEventListener('change', handler);
  return () => listener.remove();
}, []);
```

### Slow Startup
```bash
# Enable Hermes
# android/gradle.properties
hermesEnabled=true

# Preload critical data
# Use React.lazy for non-critical screens
# Defer analytics initialization
```

## Profiling Commands

```bash
# Android CPU profiler
adb shell am start -n com.yourapp/.MainActivity --es "profiler" "true"

# iOS Instruments
xcrun instruments -t "Time Profiler" -D output.trace -w "iPhone" com.yourapp

# React DevTools profiler
npx react-devtools

# Flipper (recommended)
# Install Flipper desktop app
# Add react-native-flipper to your project
```

## Problem-to-Solution Mapping

| Problem | Solution |
|---------|----------|
| Janky scrolling | Use FlashList, optimize renderItem |
| Slow startup | Enable Hermes, lazy load, defer analytics |
| Memory leak | Clean up subscriptions, cancel async |
| Large bundle | Remove barrel exports, analyze with visualizer |
| Slow animations | Use Reanimated, native driver |
| Bridge overhead | Use Turbo Modules / JSI |
| Image loading slow | Use FastImage with caching |
| Re-render cascade | React.memo, useCallback, useMemo |

## Attribution

Based on [react-native-best-practices](https://github.com/callstackincubator/agent-skills) by Callstack, from "The Ultimate Guide to React Native Optimization".
