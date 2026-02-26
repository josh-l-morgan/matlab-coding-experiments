length=40;
field=zeros(100,100);

for i = 1:200
    field=zeros(100,100);
    d=i/50-1;
    x(i)=cos(d*pi)*length;
    y(i)=sin(d*pi)*length;
    field(fix(x(i)+50),fix(y(i))+50)=50;
    image(field),pause(.1)
end
