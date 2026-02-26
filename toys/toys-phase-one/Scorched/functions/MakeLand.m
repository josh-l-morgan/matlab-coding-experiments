function[field]=MakeLand()
colormap colorcube


g=[1 2 4 6 10 12 12 12 10 6 4 2 1];
g=g/sum(g(:));


good=0;
while good==0
YfieldS=400;
XfieldS=1000;
field=zeros(YfieldS,XfieldS);

y=rand*YfieldS *.5 + YfieldS*.1;
c=0; a=0;
for i = 1:1000
    a=randn*5;
    c=(c+a)*.5;
    if abs(y-YfieldS*.3)>YfieldS/6;
    % a=a+(YfieldS-y)/YfieldS;
    end
    y=y+c;
    y=min(y,YfieldS);
    y=max(y,1);
    Y(i)=y;
end

%%Smooth
for i=1:1000
   s=round(5+rand*20); 
   ym=Y(max(1,i-s):min(1000,i+s));
   g=fspecial('gaussian',[1,size(ym,2)],6);
    ym=sum(ym.* g);
   Y(i)=median(ym); 
end


%Draw field
for i=1:1000
    field(1:round(Y(i)),i)=1;  
end

if sum(sum(field(YfieldS*.7:YfieldS,:)))==0
    if sum(sum(~field(1:YfieldS*.3,:)))==0
        good=1;
    end
end
end









