import React, { useEffect, useRef, useState } from "react";
import { Animated, Easing, StyleSheet, View } from "react-native";
import Svg, { Circle, Ellipse, Path, Rect, Defs, LinearGradient, Stop } from "react-native-svg";
import { SnowCharacter } from "./SnowCharacter";

// Animated battle: snowballs arc from my ducks to the enemy wall,
// impact bursts, wall shake, knocked ducks tumble off.

interface Props {
  attackerMold: string;
  attackerScarf: string;
  defenderMold: string;
  defenderScarf: string;
  defenderCount: number;
  knocked: number;
  playKey: number; // increment to replay
}

const W = 340, H = 210;

export function BattleScene(p: Props) {
  const balls = useRef(Array.from({ length: 10 }, () => new Animated.Value(0))).current;
  const shake = useRef(new Animated.Value(0)).current;
  const [fallen, setFallen] = useState(0);

  useEffect(() => {
    if (!p.playKey) return;
    setFallen(0);
    balls.forEach((b) => b.setValue(0));
    const seq = balls.map((b, i) =>
      Animated.timing(b, { toValue: 1, duration: 620, delay: i * 260, easing: Easing.out(Easing.quad), useNativeDriver: true })
    );
    Animated.parallel(seq).start();
    // impacts: shake + ducks fall as balls land
    const timers = balls.map((_, i) =>
      setTimeout(() => {
        Animated.sequence([
          Animated.timing(shake, { toValue: 1, duration: 45, useNativeDriver: true }),
          Animated.timing(shake, { toValue: -1, duration: 45, useNativeDriver: true }),
          Animated.timing(shake, { toValue: 0, duration: 45, useNativeDriver: true }),
        ]).start();
        setFallen((f) => Math.min(p.knocked, f + (i < p.knocked ? 1 : 0)));
      }, i * 260 + 600)
    );
    return () => timers.forEach(clearTimeout);
  }, [p.playKey]);

  const shakeX = shake.interpolate({ inputRange: [-1, 1], outputRange: [-4, 4] });
  const defenders = Array.from({ length: Math.min(p.defenderCount, 8) });

  return (
    <View style={styles.scene}>
      <Svg width={W} height={H} style={StyleSheet.absoluteFill}>
        <Defs>
          <LinearGradient id="sky" x1="0" y1="0" x2="0" y2="1">
            <Stop offset="0" stopColor="#BFE0F7" />
            <Stop offset="1" stopColor="#EFF7FF" />
          </LinearGradient>
        </Defs>
        <Rect x="0" y="0" width={W} height={H} fill="url(#sky)" />
        <Circle cx="296" cy="34" r="17" fill="#FFF3C4" />
        <Ellipse cx="70" cy="196" rx="150" ry="34" fill="#FFFFFF" />
        <Ellipse cx="300" cy="202" rx="140" ry="30" fill="#F2F8FF" />
        {/* enemy wall with battlements */}
        <Path d="M238 96 h14 v-12 h16 v12 h14 v-12 h16 v12 h14 v74 h-74 Z" fill="#DCEBF8" stroke="#A9C8E4" strokeWidth="2" />
        <Path d="M238 130 h74 M238 152 h74" stroke="#B9D4EC" strokeWidth="2" />
      </Svg>

      {/* attackers */}
      <View style={[styles.fighter, { left: 18, bottom: 26 }]}>
        <SnowCharacter moldId={p.attackerMold} size={64} scarf={p.attackerScarf} />
      </View>
      <View style={[styles.fighter, { left: 74, bottom: 14 }]}>
        <SnowCharacter moldId={p.attackerMold} size={48} scarf={p.attackerScarf} />
      </View>

      {/* defenders on wall */}
      <Animated.View style={[styles.wall, { transform: [{ translateX: shakeX }] }]}>
        {defenders.map((_, i) => {
          const col = i % 4, row = Math.floor(i / 4);
          const isFallen = i < fallen;
          return (
            <View key={i} style={{
              position: "absolute", left: col * 26, top: row * 34,
              opacity: isFallen ? 0.25 : 1,
              transform: [{ rotate: isFallen ? "70deg" : "0deg" }, { translateY: isFallen ? 26 : 0 }],
            }}>
              <SnowCharacter moldId={p.defenderMold} size={36} scarf={p.defenderScarf} ice={1} />
            </View>
          );
        })}
      </Animated.View>

      {/* snowballs on arcs */}
      {balls.map((b, i) => {
        const tx = b.interpolate({ inputRange: [0, 1], outputRange: [70, 252 + (i % 4) * 22] });
        const ty = b.interpolate({ inputRange: [0, 0.5, 1], outputRange: [128, 34, 96 + Math.floor(i / 4) * 30] });
        const op = b.interpolate({ inputRange: [0, 0.05, 0.92, 1], outputRange: [0, 1, 1, 0] });
        return (
          <Animated.View key={i} style={[styles.ball, { opacity: op, transform: [{ translateX: tx }, { translateY: ty }] }]} />
        );
      })}
    </View>
  );
}

const styles = StyleSheet.create({
  scene: { width: W, height: H, borderRadius: 24, overflow: "hidden", alignSelf: "center", backgroundColor: "#EFF7FF" },
  fighter: { position: "absolute" },
  wall: { position: "absolute", right: 34, top: 44, width: 110, height: 80 },
  ball: {
    position: "absolute", left: 0, top: 0, width: 13, height: 13, borderRadius: 7,
    backgroundColor: "#FFFFFF", borderWidth: 1.5, borderColor: "#B9D4EC",
    shadowColor: "#5B7DB1", shadowOpacity: 0.35, shadowRadius: 4, elevation: 3,
  },
});
