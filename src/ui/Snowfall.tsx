import React, { useEffect, useRef } from "react";
import { Animated, Dimensions, StyleSheet, View } from "react-native";

const FLAKES = Array.from({ length: 14 }, (_, i) => ({
  id: i,
  leftPct: ((i * 19 + 7) % 94) + 3,
  size: 5 + (i % 4) * 2,
  duration: 6500 + (i % 5) * 1600,
  delay: (i % 7) * 700,
  opacity: 0.35 + (i % 3) * 0.2,
}));

export function Snowfall() {
  const height = Dimensions.get("window").height || 800;
  const anims = useRef(FLAKES.map(() => new Animated.Value(0))).current;

  useEffect(() => {
    const loops = anims.map((val, idx) => {
      const flake = FLAKES[idx];
      return Animated.loop(
        Animated.sequence([
          Animated.delay(flake.delay),
          Animated.timing(val, {
            toValue: 1,
            duration: flake.duration,
            useNativeDriver: true,
          }),
          Animated.timing(val, {
            toValue: 0,
            duration: 0,
            useNativeDriver: true,
          }),
        ])
      );
    });
    loops.forEach((l) => l.start());
    return () => loops.forEach((l) => l.stop());
  }, [anims]);

  return (
    <View style={styles.layer} pointerEvents="none">
      {FLAKES.map((flake, idx) => {
        const translateY = anims[idx].interpolate({
          inputRange: [0, 1],
          outputRange: [-20, height + 20],
        });
        const translateX = anims[idx].interpolate({
          inputRange: [0, 0.5, 1],
          outputRange: [0, idx % 2 === 0 ? 14 : -14, 0],
        });
        return (
          <Animated.View
            key={flake.id}
            style={[
              styles.flake,
              {
                left: `${flake.leftPct}%`,
                width: flake.size,
                height: flake.size,
                borderRadius: flake.size / 2,
                opacity: flake.opacity,
                transform: [{ translateY }, { translateX }],
              },
            ]}
          />
        );
      })}
    </View>
  );
}

const styles = StyleSheet.create({
  layer: {
    ...StyleSheet.absoluteFillObject,
    overflow: "hidden",
  },
  flake: {
    position: "absolute",
    top: 0,
    backgroundColor: "#FFFFFF",
  },
});
