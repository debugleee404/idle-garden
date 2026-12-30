import React from "react";
import Svg, { Circle, Ellipse, Path, Rect, G, Defs, LinearGradient, Stop } from "react-native-svg";

// Vector snow characters drawn in code: no emoji, no AI image.
// Each mold gets a body silhouette, face, and nation scarf.
// Ice level adds a translucent shell with a specular highlight (Fresnel-ish rim).

const BODY: Record<string, { main: string; shade: string; accent: string }> = {
  duck: { main: "#FFFFFF", shade: "#DCE8F5", accent: "#F5A623" },
  rabbit: { main: "#FFFFFF", shade: "#E4DEF5", accent: "#F2A7C3" },
  bear: { main: "#F4E9DC", shade: "#DCC3A5", accent: "#8A5A33" },
  cat: { main: "#FFFFFF", shade: "#E2E2F0", accent: "#9B7ED9" },
  penguin: { main: "#3A4A63", shade: "#26334A", accent: "#F5A623" },
  snowman: { main: "#FFFFFF", shade: "#DCE8F5", accent: "#E4572E" },
  "gold-duck": { main: "#FFE9A8", shade: "#F5C542", accent: "#E4572E" },
};

export function SnowCharacter({
  moldId = "duck",
  size = 56,
  scarf = "#5B7DB1",
  ice = 0,
}: {
  moldId?: string;
  size?: number;
  scarf?: string;
  ice?: number;
}) {
  const c = BODY[moldId] || BODY.duck;
  const belly = moldId === "penguin" ? "#FFFFFF" : c.shade;
  return (
    <Svg width={size} height={size} viewBox="0 0 100 100">
      <Defs>
        <LinearGradient id="body" x1="0" y1="0" x2="0" y2="1">
          <Stop offset="0" stopColor={c.main} />
          <Stop offset="1" stopColor={c.shade} />
        </LinearGradient>
        <LinearGradient id="iceShell" x1="0" y1="0" x2="1" y2="1">
          <Stop offset="0" stopColor="#EAF7FF" stopOpacity={0.15 + ice * 0.12} />
          <Stop offset="0.5" stopColor="#BFE6FF" stopOpacity={0.05 + ice * 0.08} />
          <Stop offset="1" stopColor="#8FD0FF" stopOpacity={0.2 + ice * 0.14} />
        </LinearGradient>
      </Defs>

      {/* ground shadow */}
      <Ellipse cx="50" cy="90" rx="30" ry="6" fill="#5B7DB1" opacity="0.18" />

      {/* ears / extras behind body */}
      {moldId === "rabbit" && (
        <G>
          <Ellipse cx="38" cy="16" rx="7" ry="16" fill="url(#body)" />
          <Ellipse cx="62" cy="16" rx="7" ry="16" fill="url(#body)" />
          <Ellipse cx="38" cy="18" rx="3.5" ry="10" fill={c.accent} opacity="0.7" />
          <Ellipse cx="62" cy="18" rx="3.5" ry="10" fill={c.accent} opacity="0.7" />
        </G>
      )}
      {moldId === "bear" && (
        <G>
          <Circle cx="30" cy="28" r="11" fill="url(#body)" />
          <Circle cx="70" cy="28" r="11" fill="url(#body)" />
          <Circle cx="30" cy="28" r="5" fill={c.accent} opacity="0.55" />
          <Circle cx="70" cy="28" r="5" fill={c.accent} opacity="0.55" />
        </G>
      )}
      {moldId === "cat" && (
        <G>
          <Path d="M28 38 L24 16 L44 28 Z" fill="url(#body)" />
          <Path d="M72 38 L76 16 L56 28 Z" fill="url(#body)" />
          <Path d="M30 32 L28 21 L39 28 Z" fill={c.accent} opacity="0.7" />
          <Path d="M70 32 L72 21 L61 28 Z" fill={c.accent} opacity="0.7" />
        </G>
      )}

      {/* body: stacked snowballs */}
      <Ellipse cx="50" cy="72" rx="32" ry="22" fill="url(#body)" />
      <Circle cx="50" cy="42" r="24" fill="url(#body)" />
      <Ellipse cx="50" cy="76" rx="19" ry="14" fill={belly} opacity="0.85" />

      {/* wings / arms */}
      <Ellipse cx="20" cy="68" rx="8" ry="14" fill={c.shade} transform="rotate(18 20 68)" />
      <Ellipse cx="80" cy="68" rx="8" ry="14" fill={c.shade} transform="rotate(-18 80 68)" />

      {/* face */}
      <Circle cx="41" cy="40" r="3.2" fill="#1B2238" />
      <Circle cx="59" cy="40" r="3.2" fill="#1B2238" />
      <Circle cx="42.2" cy="38.8" r="1.1" fill="#FFFFFF" />
      <Circle cx="60.2" cy="38.8" r="1.1" fill="#FFFFFF" />
      <Ellipse cx="33" cy="48" rx="5" ry="3.4" fill="#F6B8C1" opacity="0.8" />
      <Ellipse cx="67" cy="48" rx="5" ry="3.4" fill="#F6B8C1" opacity="0.8" />
      {(moldId === "duck" || moldId === "gold-duck" || moldId === "penguin") && (
        <Ellipse cx="50" cy="48" rx="8" ry="4.6" fill={c.accent} />
      )}
      {moldId === "snowman" && <Path d="M50 44 L66 48 L50 52 Z" fill={c.accent} />}
      {(moldId === "bear" || moldId === "cat" || moldId === "rabbit") && (
        <G>
          <Ellipse cx="50" cy="47" rx="4" ry="3" fill={c.accent} />
          <Path d="M44 54 Q50 58 56 54" stroke="#1B2238" strokeWidth="2" fill="none" strokeLinecap="round" />
        </G>
      )}

      {/* nation scarf */}
      <Rect x="30" y="58" width="40" height="9" rx="4.5" fill={scarf} />
      <Rect x="60" y="64" width="9" height="16" rx="4" fill={scarf} opacity="0.85" />

      {/* ice shell + specular highlight */}
      {ice > 0 && (
        <G>
          <Ellipse cx="50" cy="58" rx="36" ry="38" fill="url(#iceShell)" />
          <Path d="M26 34 Q34 20 50 18" stroke="#FFFFFF" strokeWidth={2 + ice} fill="none" strokeLinecap="round" opacity={0.35 + ice * 0.18} />
          <Circle cx="72" cy="30" r={2 + ice} fill="#FFFFFF" opacity="0.8" />
        </G>
      )}
    </Svg>
  );
}
