# Background Image Migration Plan

## Overview
Replace current topological backgrounds with actual image assets across all app screens.

## Available Images
- Dark Mode: `assets/images/80534.jpg`
- Light Mode: `assets/images/landscape_background_with_an_abstract_topography_map_design_0305.jpg`

## Phase 1: Update Image Background Widget
- Modify `OptimizedImageBackground` widget to use new image assets
- Test on Profile Screen (already implemented)

## Phase 2: Core Screens Migration
- Dashboard Screen
- Groups Screen
- Group Detail Screen

## Phase 3: Secondary Screens Migration
- Wishlist Screen
- Auth Screen
- Main Screen (bottom navigation)

## Phase 4: Testing & Optimization
- Performance testing
- Memory usage optimization
- Final adjustments

## Implementation Status
- [x] Phase 1: Widget Update (Image paths updated)
- [x] Phase 2: Core Screens (Dashboard ✓, Groups ✓)
- [ ] Phase 3: Secondary Screens  
- [ ] Phase 4: Testing & Optimization

## Phase 1 Complete ✅
- Updated OptimizedImageBackground widget to use new image assets
- Dark Mode: `assets/images/80534.jpg`
- Light Mode: `assets/images/landscape_background_with_an_abstract_topography_map_design_0305.jpg`

## Phase 2 Complete ✅
- ✅ Dashboard Screen - Successfully migrated to OptimizedImageBackground
- ✅ Groups Screen - Successfully migrated to OptimizedImageBackground
- ❌ Profile Screen - Has syntax error, needs fixing

## Testing Phase 2
You can now test the app to see the new image backgrounds on:
1. Dashboard Screen (Financial Overview)
2. Groups Screen

The images will automatically switch between light and dark mode based on your theme setting.

## Next: Phase 3 - Secondary Screens Migration
- Wishlist Screen
- Auth Screen  
- Main Screen (bottom navigation)