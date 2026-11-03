# Logo « asime » : pièce sur le i, police Bricolage ExtraBold (celle du logo d'origine).
from PIL import Image, ImageDraw, ImageFont
import json, sys
S, DEST = sys.argv[1], sys.argv[2]
FONT='assets/fonts/BricolageGrotesque-ExtraBold.ttf'
CREME=(252,246,234,255)
orig=Image.open('assets/Logo « asi » sur fond magenta.png').convert('RGBA')

# Pièce : disque de rayon 141 autour de (1003, 419).
cx,cy,r=1003,419,141
piece=orig.crop((cx-r,cy-r,cx+r,cy+r))
m=Image.new('L',(16*r,16*r),0); ImageDraw.Draw(m).ellipse((0,0,16*r-1,16*r-1),fill=255)
m=m.resize((2*r,2*r),Image.LANCZOS)
from PIL import ImageChops
piece.putalpha(ImageChops.multiply(piece.getchannel('A'),m))

TEXTE='asıme'   # ı sans point : la pièce fait le point
LARGEUR=980
f0=ImageFont.truetype(FONT,400)
taille=400*LARGEUR/(f0.getbbox(TEXTE)[2]-f0.getbbox(TEXTE)[0])
f=ImageFont.truetype(FONT,round(taille))
bb=f.getbbox(TEXTE); xa=f.getbbox('a')
hx=xa[3]-xa[1]
ech=hx/405*1.3
diam=round(282*ech)
p=piece.resize((diam,diam),Image.LANCZOS)

# Placement : de haut de la pièce jusqu'à la ligne de base, centré vers y=615.
i_bb=f.getbbox('ı'); x_i=f.getlength('as')
haut_i=i_bb[1]
piece_haut=haut_i-121*ech-diam/2
total=bb[3]-piece_haut
Y0=615-total/2-piece_haut
X0=(1254-(bb[2]-bb[0]))/2-bb[0]

morceaux={}
calque=Image.new('RGBA',(1254,1254),(0,0,0,0))
for k,c in enumerate(TEXTE):
    x=X0+f.getlength(TEXTE[:k]); cb=f.getbbox(c)
    img=Image.new('RGBA',(cb[2]-cb[0]+4,cb[3]-cb[1]+4),(0,0,0,0))
    ImageDraw.Draw(img).text((-cb[0]+2,-cb[1]+2),c,font=f,fill=CREME)
    gx,gy=round(x+cb[0]-2),round(Y0+cb[1]-2)
    calque.alpha_composite(img,(gx,gy))
    nom={'a':'a','s':'s','ı':'i','m':'m','e':'e'}[c]
    morceaux[nom]=(img,(gx,gy,gx+img.width,gy+img.height))
px=round(X0+x_i+(i_bb[0]+i_bb[2])/2-diam/2); py=round(Y0+haut_i-121*ech-diam/2)
calque.alpha_composite(p,(px,py))
morceaux['piece']=(p,(px,py,px+diam,py+diam))

for fond_nom,sortie in [('fond_vide.png','logo_arrondi.png'),('fond_plein.png','logo_plein.png')]:
    t=Image.open(S+'/'+fond_nom).convert('RGBA'); t.alpha_composite(calque); t.save(S+'/'+sortie)

# Images de l'appli
plein=Image.open(S+'/logo_plein.png')
plein.crop((40,40,1214,1214)).resize((1024,1024),Image.LANCZOS).convert('RGB').save(DEST+'/assets/icone/icone_pleine.png')
avant=Image.new('RGBA',(1024,1024),(0,0,0,0))
avant.alpha_composite(plein.crop((40,40,1214,1214)).resize((737,737),Image.LANCZOS),(143,143))
avant.save(DEST+'/assets/icone/icone_avant_plan.png')
Image.open(S+'/logo_arrondi.png').resize((256,256),Image.LANCZOS).save(DEST+'/assets/images/logo_asime.png')
Image.open(S+'/logo_arrondi.png').save(DEST+'/assets/Logo « asime » sur fond magenta.png')

# Morceaux de l'animation (réduits à 60 %), positions dans le logo de 1254 px.
positions={}
for nom,(img,box) in morceaux.items():
    img.resize((max(1,round(img.width*0.6)),max(1,round(img.height*0.6))),Image.LANCZOS).save(
        DEST+('/assets/images/intro/piece.png' if nom=='piece' else f'/assets/images/intro/lettre_{nom}.png'))
    positions[nom]=box
print(json.dumps(positions))
