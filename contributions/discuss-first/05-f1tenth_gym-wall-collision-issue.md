# Wall collisions are detected too early when lidar_dist is set

*(Issue draft, no patch: the right fix depends on a design choice.)*

Since #144 the map scan starts at the LiDAR position, but `RaceCar.side_distances`, which `check_ttc` compares with the scan, are still distances from the vehicle's reference point to its sides.

One car driving at 1 m/s towards a wall at x = 15 (main at 4fdb9c7):

| lidar_dist | x when the collision is flagged |
|---|---|
| 0.1 | 14.717 |
| 0.2 | 14.627 |
| 0.275 | 14.537 |

The position should not depend on `lidar_dist`, but each additional 0.1 m stops the car about 0.1 m earlier.

The distances could be computed from the LiDAR position. However, they currently use `(lf + lr) / 2` as the distance to the front, so a typical LiDAR offset can be in front of that rectangle. The rewritten simulator on `dev-humble` already computes them from the LiDAR position using the body length. Is a fix on `main` still wanted?

AI assistance was used to investigate this and to draft this description.
