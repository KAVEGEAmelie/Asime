from PIL import Image
import numpy as np, sys
S=sys.argv[1]
src=np.array(Image.open('assets/Logo « asi » sur fond magenta.png').convert('RGBA')).astype(float)
H,W,_=src.shape
yy,xx=np.mgrid[0:H,0:W]
R,G,B,A=[src[...,i] for i in range(4)]
rose=(R>150)&(G<40)&(B>70)          # cercles roses (pas les bords des lettres crème)
fond=(A>240)&(G<12)&(R>105)&(R<160)
bbox=(xx>130)&(xx<1170)&(yy>260)&(yy<910)
echant=fond&~bbox
cols=lambda m:[np.ones(m.sum()),xx[m],yy[m],xx[m]*yy[m],yy[m]**2,xx[m]**2]
X=np.stack(cols(echant),1)
F=np.stack(cols(np.ones((H,W),bool)),1)
model=np.zeros_like(src)
for c in range(3):
    coef,*_=np.linalg.lstsq(X,src[...,c][echant],rcond=None)
    model[...,c]=(F@coef).reshape(H,W)
from PIL import ImageFilter
# Fond entièrement lisse ; seuls les coins (cercles roses) gardent les pixels d'origine,
# avec une transition douce pour ne laisser aucune marque.
coins=((xx<440)&(yy<380))|((xx>720)&(yy>840))
garde=Image.fromarray(((rose&coins)*255).astype('uint8')).filter(ImageFilter.MaxFilter(9)).filter(ImageFilter.GaussianBlur(4))
g=np.array(garde)/255.0
out=src.copy()
for c in range(3):
    out[...,c]=np.where(A>200, g*src[...,c]+(1-g)*model[...,c], src[...,c])
Image.fromarray(out.clip(0,255).astype('uint8')).save(S+'/fond_vide.png')
# Version pleine (sans coins arrondis transparents), pour l'icône carrée.
plein=out.copy()
for c in range(3):
    plein[...,c]=np.where(A>200, out[...,c], model[...,c])
plein[...,3]=255
Image.fromarray(plein.clip(0,255).astype('uint8')).save(S+'/fond_plein.png')
