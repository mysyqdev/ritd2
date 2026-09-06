# Rover In The Dark 2


## Roadmap
- [~] Movable rocks like Sokoban
    - [ ] After moving a rock check for collision with other objects as well
- [x] Batteries
- [ ] Gears
- [ ] Level editor
- [ ] Scan doesn't go through rocks


## Inspirations
* Baba is You
* Sokoban


## Docs
* Rocks and other objects could be stored in a 2d map for O(1) collision check we can sacrifice some memory
* However, this way rendering performance will worsen, cause now we have to iterate through the whole 2d map (256 objects)
* Rendering happens every frame. Collision detections only so often.
- Decided to stay on simple arrays for rendering and collisoin detection. Simple and won't really affect performance so much
* Unless we're dealing with another collision detection after moving the rock. Which in worst case would result in a O(n^2) time complexity. But it happens only so often. So maybe nothing scary?
