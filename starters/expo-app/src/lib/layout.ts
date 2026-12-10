export type LayoutMode = 'folded' | 'phone' | 'landscape' | 'unfolded';

// Same widths the agent screenshots: a folded phone, a normal phone,
// sideways, and a wide unfolded window.
export function layoutMode(width: number, height: number): LayoutMode {
  if (width >= 900) return 'unfolded';
  if (width > height && width < 900) return 'landscape';
  if (width <= 360) return 'folded';
  return 'phone';
}
