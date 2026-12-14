import { useEffect } from 'react';

import { observe } from '@/lib/observe';

const noop = () => {};

// In Expo Go there is no Observe module, so this does nothing there.
const observeHooks = observe;
const useMarkInteractive = observeHooks
  ? () => observeHooks.useObserve().markInteractive
  : () => noop;

// With the Expo Router Observe integration, markInteractive has to run inside a
// screen. A call from the root layout records nothing. Calling it again is safe;
// only the first call in a session is kept.
export function MarkReady() {
  const markInteractive = useMarkInteractive();
  useEffect(() => {
    markInteractive();
  }, [markInteractive]);
  return null;
}
