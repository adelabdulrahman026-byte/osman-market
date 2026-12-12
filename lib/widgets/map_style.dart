import 'package:flutter/material.dart';

/// The map draws with the tile server's own colours.
///
/// There used to be a colour matrix here that desaturated the tiles and lifted
/// brightness by +38, meant to stop the map fighting the app palette. It made
/// the whole map look washed out and hard to read, which is worse than a map
/// that looks like a map. What is left is the seam the screens call, so a
/// future style change has one place to live.
Widget plainTiles(BuildContext context, Widget tile, dynamic _) => tile;
