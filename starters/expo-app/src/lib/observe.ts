import { isRunningInExpoGo } from 'expo';

// Expo Go does not include the Observe native module, and importing expo-observe there
// stops the app at launch. Load it only in a real build (internal, TestFlight, AppDrop,
// simulator) and on web. In Expo Go the app runs without Observe.
type ObserveModule = typeof import('expo-observe');

export const observe: ObserveModule | null = isRunningInExpoGo()
  ? null
  : // eslint-disable-next-line @typescript-eslint/no-require-imports
    (require('expo-observe') as ObserveModule);
