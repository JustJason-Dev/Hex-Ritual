# Hex-Ritual
Standalone FiveM resource. Requires OneSync for server-side player positions and routing buckets. No framework dependencies.

Install: extract Hex-Ritual into resources and add `ensure Hex-Ritual` to server.cfg.
Commands: `/ritual` opens/closes the menu; `/ritualcancel` leaves a ritual or cancels an uninvoked lobby; `/endritual` ends a ritual (host only). Backspace/Escape closes menu without leaving.
Host chooses an invocation and clicks Invoke. All 12 rituals support solo play; others may optionally join nearby before invocation. No automatic player animations are applied; participants may use their own emotes. Active rituals persist at their original location until the host uses /endritual or disconnects, exceeds Config.LeaderMaxDistance (30 metres by default), changes routing bucket, or the resource/server stops. The host can walk away within the distance limit. Other participants may leave without ending the ritual. A small non-interactive host-only reminder stays visible while active. Rituals are cosmetic only.
Config.lua controls colors, participant minimums, maximum, radius, lobby timeout, cooldown and particle settings. Graphics are embedded SVG and CSS, no external assets. World circles are native DrawPoly geometry on a flat plane, best used on level ground. Particle tint support varies by effect. 

Ground sigil thickness: Config.SigilLineWidth (metres), Config.SigilOpacity (0-255). Native DrawPoly filled strokes replace thin DrawLine strokes. Best on flat ground.

## Unique ritual visuals
Each ritual has a distinct cached ground geometry, sigil RGB color, effect RGB color and motion profile. Native markers provide tiny fireflies; native non-looped particles provide smoke, sparks and flame visuals. Particle names and scales are configurable; actual availability and tint support vary by game build. No actual fire or damage natives are used. Flat ground recommended.

Visual flames: Blood Moon, Banishing and Solar Invocation use animated native DrawMarker geometry only, not flame particles or fire entities. Adjust VisualFlameHeight and VisualFlameWidth in config.lua.

## Smoke profiles
Nine rituals have independent native non-looped smoke profiles in Config.Smoke.profiles. Protection, Restoration and Solar Invocation intentionally have no smoke. Flame markers are unchanged. Smoke tint and plume behavior depend on GTA particle support. Existing smoke fades naturally after ending a ritual.

## Particle flame update
Blood Moon, Banishing and Solar Invocation use local looped ambient candle flame particles instead of marker stacks. Adjust centerScale and ringScale in Config.FlameParticles. Handles are stopped on ritual end, leaving render range or resource stop. No fire or explosion natives are called. Particle availability, appearance and harmlessness require live testing on your game build.

Latest update: Banishing flame scale 8.0, Blood Moon 4.5, Solar Invocation 5.0; Restoration uses a four-petal bloom inside a ring.

Smooth sigils: cached native triangle meshes, adaptive curve resolution, rounded joins/caps and configurable ground offset. Flat ground recommended; higher resolution increases draw calls.

### Shadow Communion smoke
Uses the core exp_grd_bzgas_smoke visual particle through the non-looped particle native only. Configure its individual profile in config.lua. Emission stops when the ritual ends; existing particles fade naturally.

## Looped smoke update
Smoke now uses core/exp_grd_bzgas_smoke with local looped handles, cleaned up on ritual end, render-distance exit or resource stop. Profiles configure count, radius, height, scale and alpha. Smoke is continuous, not timed bursts; tint is not applied.
