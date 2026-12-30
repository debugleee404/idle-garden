import React from "react";
import { StyleSheet, View } from "react-native";
import Svg, { Circle, Ellipse, Path, Rect, Defs, LinearGradient, Stop } from "react-native-svg";

// Layered castle backdrop: sky, sun, distant hills, snow ground, wall.
// Children (ducks) render on top, so the castle reads as a scene, not a table.

export function CastleScene({ accent = "#5B7DB1", children }: { accent?: string; children?: React.ReactNode }) {
  return (
    <View style={styles.scene}>
      <Svg width="100%" height="100%" viewBox="0 0 340 300" preserveAspectRatio="none" style={StyleSheet.absoluteFill}>
        <Defs>
          <LinearGradient id="csky" x1="0" y1="0" x2="0" y2="1">
            <Stop offset="0" stopColor="#AED6F5" />
            <Stop offset="0.6" stopColor="#E3F1FD" />
            <Stop offset="1" stopColor="#FFFFFF" />
          </LinearGradient>
          <LinearGradient id="wall" x1="0" y1="0" x2="0" y2="1">
            <Stop offset="0" stopColor="#EFF6FE" />
            <Stop offset="1" stopColor="#C9DEF2" />
          </LinearGradient>
        </Defs>
        <Rect x="0" y="0" width="340" height="300" fill="url(#csky)" />
        <Circle cx="292" cy="42" r="20" fill="#FFF3C4" />
        <Circle cx="292" cy="42" r="30" fill="#FFF3C4" opacity="0.35" />
        <Ellipse cx="40" cy="150" rx="130" ry="52" fill="#DCEBF8" />
        <Ellipse cx="320" cy="158" rx="120" ry="48" fill="#D2E4F5" />
        {/* towers */}
        <Path d="M18 118 h16 v-14 h14 v14 h16 v150 h-46 Z" fill="url(#wall)" stroke="#A9C8E4" strokeWidth="2" />
        <Path d="M276 118 h16 v-14 h14 v14 h16 v150 h-46 Z" fill="url(#wall)" stroke="#A9C8E4" strokeWidth="2" />
        {/* flags */}
        <Path d="M41 104 v-26 l20 7 l-20 7" fill={accent} />
        <Path d="M299 104 v-26 l20 7 l-20 7" fill={accent} />
        {/* main wall */}
        <Rect x="58" y="150" width="224" height="118" fill="url(#wall)" stroke="#A9C8E4" strokeWidth="2" />
        <Path d="M58 182 h224 M58 214 h224 M58 246 h224" stroke="#B9D4EC" strokeWidth="2" />
        <Ellipse cx="170" cy="292" rx="200" ry="26" fill="#FFFFFF" />
      </Svg>
      <View style={styles.content}>{children}</View>
    </View>
  );
}

const styles = StyleSheet.create({
  scene: { borderRadius: 24, overflow: "hidden", minHeight: 300 },
  content: { paddingTop: 64, paddingHorizontal: 62, paddingBottom: 18 },
});
