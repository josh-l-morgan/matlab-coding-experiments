function[xv,yv]=circ(x,y,xc1,yc1,xv,yv,g)
%%changes velocity relative to attractor

   xd=x-xc1;
   yd=y-yc1;
   h=sqrt(xd^2+yd^2);
   
   g=100%/((h+1));
   xg=sqrt(abs(g^2/(1+(yd/xd)^2)));
   yg=sqrt(abs(g^2-xg^2));
   if xd<0
        xv=xv+xg;
   else
       xv=xv-xg;
   end
   if yd<0
       yv=yv+yg;
   else
       yv=yv-yg;
   end