import { DarkTheme, DefaultTheme, ThemeProvider } from 'expo-router';
import * as SplashScreen from 'expo-splash-screen';
import { useColorScheme } from 'react-native';

import { AnimatedSplashOverlay } from '@/components/animated-icon';
import AppTabs from '@/components/app-tabs';
import { observe } from '@/lib/observe';

SplashScreen.preventAutoHideAsync();

// SDK 58: one configure() call, before screens mount. Each later call replaces the whole config.
// Debug builds do not send metrics unless dispatchInDebug is true. Leave it off for a store build.
// Skipped in Expo Go, which has no Observe module (see src/lib/observe.ts).
observe?.Observe.configure({
  integrations: { 'expo-router': true },
});

function TabLayout() {
  const colorScheme = useColorScheme();
  return (
    <ThemeProvider value={colorScheme === 'dark' ? DarkTheme : DefaultTheme}>
      <AnimatedSplashOverlay />
      <AppTabs />
    </ThemeProvider>
  );
}

export default observe ? observe.ObserveRoot.wrap(TabLayout) : TabLayout;
