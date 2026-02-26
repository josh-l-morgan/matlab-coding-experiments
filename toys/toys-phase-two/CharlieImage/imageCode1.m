while 1
colormap gray(256);
fsize = 10;
field = zeros(fsize);
fAx = subplot(1,1,1);
    image(255-field),pause(.01)

while sum(field>0)< sum((field+1)>0)
    [pressed Ax] = getMyIn;
    pressed = round(pressed);
    pressed((pressed<1)|(pressed>fsize))=0;
    pressed= pressed(prod(pressed,2)>0,:);
    if ~isempty(pressed)
       pind = sub2ind([fsize fsize],pressed(:,2),pressed(:,1));
       field(pind) = 300;
    end
    image(255-field),pause(.01)
    field>0
end
end

