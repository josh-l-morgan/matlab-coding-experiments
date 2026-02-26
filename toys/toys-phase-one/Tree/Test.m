'start'
colormap gray

%%br 
%(ID,1,1)=angle, (ID,1,2)=length, (ID,2,1)=growthrate,(ID,2,2)=diameter. 
% (ID,5,1)=y, (ID,5,2)=x, for first point

%%user variables
step=1; %length between nodes
reps=100; %reps

br=zeros(1,70,2);
br(1,1,2)=1; % length
br(1,2,1)=1; %set growth rate
br(1,2,2)=3; %diameter

bnum=1;
fields=100;
field=zeros(fields);

for rep=1:reps

%Grow
for b=1:bnum
br(b,(br(b,1,2))+1,2)=br(b,(br(b,1,2)),2)+cos(br(b,1,1))*step,pause
br(b,(br(b,1,2))+1,1)=br(b,(br(b,1,2)),1)+sin(br(b,1,1))*step;
br(b,1,2)=br(b,1,2)+1;
end



%Paint nodes
for b=1:bnum,   for node=1:br(b,1,2)
        field(fix(br(b,4+node,1))+fields/2,fix(br(b,4+node,2))+fields/2)=50;
        node
end,end

end %reps

%image
image(field)

'stop'