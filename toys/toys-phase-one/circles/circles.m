colormap gray

fsize=600;
rad=20;

field=zeros(fsize);
image(field*300); pause(.01)
cent=[fsize/2 fsize/2];

field=field+circ(field,cent,rad);
image(field*300), pause(.01)

field=field+circ(field,[cent(1)-rad cent(2)],rad);
image(field*300), pause(.01)

[x y]=find(field>1);

for i=1:size(x,1)
    field=field+circ(field,[x(i) y(i)],rad);
end

image(field*300), pause(.01)







