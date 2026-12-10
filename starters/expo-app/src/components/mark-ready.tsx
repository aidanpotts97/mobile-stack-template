import { useObserve } from 'expo-observe';
import { useEffect } from 'react';

// With the Expo Router Observe integration, markInteractive has to run inside a
// screen. A call from the root layout records nothing. Calling it again is safe;
// only the first call in a session is kept.
export function MarkReady() {
  const { markInteractive } = useObserve();
  useEffect(() => {
    markInteractive();
  }, [markInteractive]);
  return null;
}
