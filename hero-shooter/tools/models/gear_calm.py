"""Hya, 2026-12-24: some gods had become visually cluttered. The last pass over everyone's gear: one big idea each.
Takes off trinkets, keeps the paint fine but quiet (CALM in rich.py), and leaves one emblem at most. Loaded last."""
import sys
g=sys.modules["gear_sky"];globals().update({k:v for k,v in vars(g).items() if not k.startswith("__")})
def off(n,names):          # "dog" takes off dog_right and dog_left too, "fletch*" everything that starts so
    have=[p[0] for p in U[n][1]]
    for w in names.split():
        hit=[h for h in have if (h.startswith(w[:-1]) if w[-1]=="*" else h in(w,w+"_right",w+"_left"))]
        if not hit:print("calm:",n,"has no",w)
        drop(n,*hit)
OFF=dict(
 zeus="eagle* clasp",poseidon="weed* horn_shell pearl fin_leg coral_1 coral_3",hades="ring key_* ribcage",
 achilles="medal knee heel_wing_*",patroclus="lyre_* satchel* stubble bandage",atalanta="boar_tusk_* knife_sheath feather_b skirt_split fletch_c pelt_fall",
 polyphemus="cheese patch club_leaf rope wrap",medusa="quiver_vial_* buckle bangle belly_plates",
 hyacinthus="vine bloom* ground* spare_* laurel_ribbon",hun_batz="codex* paint_* brush_* hand_mark",
 ah_puch="cigar* staff_ribbon ankle_bell",camazotz="trophy_1* trophy_2* ear_ring_* tooth_bow sash vein_*",
 chang_e="halo_in pendant tassel mirror pin dangle sash_b",ne_zha="lock_charm brick armband wing_leaf_* flare",
 hephaestus="pocket chisel_* beard_ring gear_* smoke hammer_band_*",arachne="needle_* thread shears choker knee_* silk_sleeve",
 charon="purse* cargo* coil_rope oar_wrap oar_lamp oar_hook rag epaulet oarlock",khepri="apron_scarab dung_ball case_line case_dot armlet leg_low pectoral_sun",
 set="scar_plate khopesh* spike ear_band war_paint mane_low",horus="chest_eye cobra_b shaft_wrap pennant quill_* tail_feather",
 ra="cobra_coil crook stole wingpane ankh_flame",freya="amber_a amber_b sword_* cat* feather_low boot_fur braid_tie",
 loki="mask* strap_* clasp spare_knife coat_edge fox_tail",thor="goat_* horn_mug bead_* spark_* boot_strap",
 xochipilli="butterfly_* nose_bar drum* rattle* ear_drop arm_feather leg_bloom*",
 siren="finray star apron",pythia="lock_r lock_l",
 heimdall="baldric sun_boss pauldron_wing teeth",sun_wukong="gourd_* tiger_tail shoulder_flame plume_eye chin_strap scarf_b",
 quetzalcoatl="staff_feather_* arm_plume anklet wing_low ear_shell conch_in tail_plume_b")
for n,w in OFF.items():off(n,w)
# one emblem at most, and never on both sides
KEEP=dict(zeus="cape",poseidon="cape",hades="cape",achilles="shield",patroclus="shield",medusa="veil",hyacinthus="chlamys_back",pythia="veil",hun_batz=None,ah_puch="mantle",camazotz="loin_flap",
 chang_e="drape",ne_zha="dudou",hephaestus="apron",arachne="abdomen",charon="cape",khepri="sun",set="cloak",horus=None,ra="back_cape",freya=None,loki="cape",thor="mjolnir",xochipilli=None,polyphemus="belly",heimdall=None,sun_wukong=None,quetzalcoatl="sash")
for n,k in KEEP.items():DECAL[n]=[d for d in DECAL.get(n,[]) if d[0]==k]
def plain(n,**c):
    for k,v in c.items():
        for q in((k,) if k in COL[n] else(k+"_right",k+"_left")):COL[n][q]=v
# fewer colours where stripes fought each other
plain("heimdall",tabard=[(1.6,GOLD),(99,IV)])
plain("xochipilli",mantle=[(3.6,(244,172,56)),(99,(210,70,130))],**{f"spray_{i}":[(13.6,(210,70,130)),(99,(244,172,56))] if i%2 else [(13.6,(210,70,130)),(99,(70,176,120))] for i in range(7)})
plain("quetzalcoatl",skirt=[(2.1,GOLD),(99,W1)],wing=[(5.2,QR),(99,QG)],collar=[(7.4,GOLD),(99,QB)],hat=(222,168,86),**{f"crown_{i}":[(11.8,QR),(99,QG)] for i in range(8)})
plain("horus",falcon_shoulder=GOLD,greave=GOLD);plain("set",cloak=(120,36,36),shoulder=GOLD);plain("ra",back_cape=[(1.6,GOLD),(99,(196,52,46))])
plain("camazotz",**{f"crest_{i}":(60,140,130) for i in range(4)});plain("ah_puch",**{f"wing_f{i}":[(14.4,OWL),(99,(84,64,52))] for i in range(6)})
# ---------- HOU YI: he shot nine suns down and left one. One sun, on his cape. ----------
off("hou_yi","sun ray_* helm_sun helm_plate topknot pin quiver mirror beast beast_horn beast_mouth gourd_* nocked nocked_tip arrow_* greave")
add("hou_yi",[("helm_crest","head",slab([(-1.1,10.3),(1.1,10.3),(.7,11.5),(0,12.5),(-.7,11.5)],"z",[(-1.9,1),(-1.6,1)])),("quiver","body",slab([(-.5,5.2),(.6,5.6),(1.8,2.0),(.7,1.6)],"x",[(2.35,1),(3.1,1)])),("fletch","body",slab([(-.6,5.6),(.4,6.0),(.0,7.2),(-1.0,6.8)],"x",[(2.45,1),(3.0,1)]))],helm_crest=GOLD,quiver=(110,70,46),fletch=EMBR,cape=LACQ,cuirass=LACQ,helm=LACQ,tunic=[(2.4,GOLD),(99,TEALG)],pauldron_2=[(7.3,GOLD),(99,LACQ)],tasset_2=LACQ)
STYLE["hou_yi"].update(tasset_right="plain",tasset_left="plain",pauldron_right="metal",pauldron_left="metal",cape="cloth",fletch="feather")
GLYPH["onesun"]=["....##....","..######..",".########.",".########.","##########","##########",".########.",".########.","..######..","....##...."]
DECAL["hou_yi"]=[("cape","south",.5,.42,"onesun",{"#":(255,190,80)})]
# ---------- PERSEPHONE: spring herself, not a queen on parade: a slim bodice, a skirt of petals, loose hair, small flowers ----------
have=[p[0] for p in U["persephone"][1] if p[1]!="weapon" and p[0] not in("head","hair","leg_right","leg_left","nose","ear_skin_right","ear_skin_left","neck_skin","thumb_right","thumb_left")]
drop("persephone",*have)
BUILD["persephone"]=(1.8,1.04,.86,.7,.78,.92)
PH,PH2,BLUSH,PETAL,PLUM=(142,74,48),(166,92,58),(250,226,226),(240,166,186),(112,58,104)
def petal(x,w,top,lo,z0,z1):return slab([(x-w*.55,top),(x+w*.55,top),(x+w,lo+1.1),(x+w*.55,lo+.3),(x,lo),(x-w*.55,lo+.3),(x-w,lo+1.1)],"z",[(z0,1),(z1,1)])
add("persephone",[("skirt","body",cut((.7,2.2,1.9,0),(2.6,1.95,1.6,0),(4.2,1.65,1.3,0),(5.0,1.2,.95,0))),
 ("petal_f","body",petal(0,1.05,4.9,1.5,-1.95,-1.3)),("petal_b","body",petal(0,1.3,4.9,1.3,1.3,1.95)),
 ("bodice","body",cut((4.9,1.22,.95,0),(6.1,1.36,1.1,0),(6.8,1.55,1.3,0,-.1),(7.3,1.5,1.1,0))),("torso","body",cut((7.0,1.42,1.0,0),(7.7,1.35,.95,0),(8.1,.9,.75,0))),
 ("sash","body",cut((4.75,1.36,1.1,0),(5.2,1.36,1.1,0))),("sash_tail","body",plate([(-.3,5.0),(.3,5.0),(.9,2.2),(.3,2.6),(0,2.0),(-.3,2.6),(-.9,2.2)],1.95,2.15)),
 ("hair_long","head",plate([(-1.5,10.6),(1.5,10.6),(1.95,8.4),(1.6,6.8),(1.8,5.4),(1.0,4.2),(.2,3.8),(-.7,4.4),(-1.6,5.2),(-1.5,6.8),(-1.95,8.4)],1.2,1.9)),
 ("lock_r","head",rod([(1.25,10.6,-1.1,.36),(1.6,9.0,-1.05,.34),(1.35,7.6,-1.25,.32),(1.6,6.2,-1.3,.26),(1.3,5.2,-1.35,.08)])),("lock_l","head",rod([(-1.25,10.6,-1.1,.36),(-1.6,9.0,-1.05,.34),(-1.4,7.8,-1.1,.26),(-1.55,7.0,-1.1,.08)])),
 ("circlet","head",cut((10.75,1.72,1.76,0,.1),(11.0,1.72,1.76,0,.1))),("peony","head",cut((10.4,.42,.4,0),(10.9,.72,.66,0),(11.5,.5,.46,0),x=1.55,z=-.75)),("peony_leaf","head",slab([(1.6,10.3),(2.5,10.2),(2.9,10.9),(2.0,10.9)],"z",[(-.6,1),(-.4,1)]))]
 +both("petal_s","body",lambda s:slab([(-.9,4.9),(.9,4.9),(1.25,2.3),(.6,1.6),(0,1.35),(-.6,1.6),(-1.25,2.3)],"x",[(min(s*1.35,s*2.1),1),(max(s*1.35,s*2.1),1)]))
 +both("arm","arm_*",lambda s:cut((4.1,.36,.5,0),(4.9,.42,.56,0),(5.1,.36,.46,0),(8.0,.52,.62,0),x=s*2.4))
 +both("sleeve","arm_*",lambda s:cut((6.4,.6,.7,0),(7.0,.68,.78,0),(7.4,.56,.66,0),x=s*2.4)),
 skirt=[(1.2,PETAL),(99,BLUSH)],petal_f=PETAL,petal_b=PETAL,petal_s_2=PETAL,bodice=PETAL,torso=PK,sash=PLUM,sash_tail=PLUM,hair=PH,hair_long=[(5.6,PH2),(99,PH)],lock_r=[(6.4,PH2),(99,PH)],lock_l=PH,circlet=LEAF,peony=(226,92,130),peony_leaf=LEAF,sleeve_2=BLUSH,arm_right=PK,arm_left=PK,leg_right=[(.35,LEAF),(99,PK)],leg_left=[(.35,LEAF),(99,PK)],bloom=(240,150,180),bloom_heart=(255,226,150))
studs("persephone","blossom","head",[(.55,11.05,-1.75),(-.45,11.1,-1.8),(-1.35,11.05,-1.2),(-1.8,11.0,0),(1.8,11.0,.5),(0,11.0,1.95)],[BLUSH,PETAL],.32)
STYLE["persephone"]=dict(hair_long="hair",lock_r="hair",lock_l="hair",petal_f="plain",petal_b="plain",petal_s_right="plain",petal_s_left="plain",bodice="plain",sash="plain",peony="plain");DECAL["persephone"]=[]
eyes("persephone",eye=(110,176,90),brow=(110,58,40),lashes=1,lip=(214,100,116),marks=[(4,4,(238,160,146)),(5,4,(238,160,146))])
