Config = {}
Config.JoinDistance = 12.0
Config.Radius = 3.0
Config.LeaderMaxDistance = 30.0 -- metres from ritual center; active rituals end beyond this distance
Config.SigilLineWidth = 0.16 -- metres; thickness of ground circle and star
Config.SigilCurveSegments = 128 -- full-size circle resolution
Config.SigilRoundedJoins = true
Config.SigilRoundedCaps = true
Config.SigilGroundOffset = 0.025 -- above ritual center plane
Config.SigilOpacity = 245 -- 0-255
Config.MaxPlayers = 8
-- Active rituals have no duration limit; only the lobby expires.
Config.LobbyTimeout = 120
Config.Cooldown = 2
Config.RenderDistance = 65.0
-- Native particle names can be swapped if your game build renders them differently.
Config.Particles = {
 mist={dict='core',name='ent_amb_smoke_foundry',scale=0.45},
 spark={dict='core',name='ent_sht_electrical_box',scale=0.35},
}
-- Ambient candle flame, not a weapon or script fire effect.
Config.FlameParticles = {dict='core', name='ent_amb_candle_flame', centerScale=8.0, bloodMoonScale=4.5, ringScale=5.0}
Config.FireflySize = 0.033 -- native marker diameter, metres
Config.FxInterval = 1800

Config.Rituals = {
    {name='Protection', description='Create a symbolic ward against harm.', min=1, color={35,180,255}, effectColor={80,255,230}, style='ward'},
    {name='Cleansing', description='Release lingering negative energy.', min=1, color={245,250,255}, effectColor={160,220,255}, style='cleanse'},
    {name='Binding', description='Symbolically unite willing participants.', min=1, color={160,65,255}, effectColor={255,95,200}, style='bind'},
    {name='Blood Moon', description='Invoke the power of the crimson moon.', min=1, color={210,15,55}, effectColor={255,65,25}, style='blood'},
    {name='Restoration', description='Celebrate renewal and recovery.', min=1, color={35,220,100}, effectColor={210,255,85}, style='flower'},
    {name='Spirit Communion', description='Reach toward the unseen world.', min=1, color={70,220,210}, effectColor={180,245,255}, style='eye'},
    {name='Banishing', description='Symbolically dismiss unwanted energies.', min=1, color={255,100,20}, effectColor={255,220,80}, style='arrows'},
    {name='Lunar Blessing', description='Honor the quiet light of the moon.', min=1, color={170,185,255}, effectColor={245,245,255}, style='moon'},
    {name='Chaos', description='Embrace unpredictable magical energy.', min=1, color={255,40,170}, effectColor={70,255,120}, style='chaos'},
    {name='Soul Awakening', description='Discover hidden spiritual potential.', min=1, color={115,65,255}, effectColor={255,170,255}, style='soul'},
    {name='Solar Invocation', description='Celebrate warmth and vitality.', min=1, color={255,205,35}, effectColor={255,115,25}, style='sun'},
    {name='Shadow Communion', description='Explore the mysteries of darkness.', min=1, color={95,35,150}, effectColor={195,70,255}, style='shadow'},
}

-- Looped smoke profiles using the working Hex-Smoke particle.
-- Radius is a fraction of ritual radius; height is relative to session center.
Config.Smoke = {
 dict='core', name='exp_grd_bzgas_smoke',
 profiles={
  cleanse={count=3,radius=0.52,height=-.7,scale=0.55,alpha=.65},
  bind={count=2,radius=0.4,height=-.7,scale=0.42,alpha=.65},
  blood={count=4,radius=0.56,height=-.7,scale=1.07,alpha=1.0},
  eye={count=3,radius=0.28,height=-.3,scale=0.65,alpha=.75},
  arrows={count=3,radius=0.64,height=-.7,scale=0.49,alpha=.7},
  moon={count=2,radius=0.56,height=-.7,scale=0.42,alpha=.55},
  chaos={count=2,radius=0.52,height=-.4,scale=0.59,alpha=.8},
  soul={count=1,radius=0.0,height=-.3,scale=0.78,alpha=.85},
  shadow={count=5,center=true,radius=0.52,height=-.7,scale=1.62,alpha=1.0},
 }
}
