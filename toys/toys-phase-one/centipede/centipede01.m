%make bug that walks
'start'
colormap colorcube(255)

reps=10000;
fsize=150;
field=ones(fsize)*240;

%% Assign colors
acolor=255; % body articulation is white
pcolor=209; % feed are red
background=240;


%% Build body(a) and legs(p)
na=4; %number of articulation points
a=zeros(na,2);
leg=10;
for n = 1:na
    ay(n)=fsize/2;
    ax(n)=fsize/2+n*10;
    br(n,1)=3*pi/2; %leg one angle
    br(n,2)=.1; %leg 2 angle
    br(n,3)=leg; %leg length
    br(n,4)=0; %leg down
    bl(n,1)=pi/2; %leg 2 angle
    bl(n,2)=-.1; %leg 2 angle
    bl(n,3)=leg; %leg length
    bl(n,4)=0; %leg up
end

%%  START REITERATIONS  
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
for rep=1:reps;
field=field*0+background; %clear field


%% check leg position
% dif angle abs(abs(ang1-angb)-pi)
for n=1:na
%% determine adjacent segment angles
if n>1 %if first segment
    SegAng1=atan2(ay(n)-ay(n-1),ax(n)-ax(n-1));else
    SegAng1=atan2(ay(n+1)-ay(n),ax(n+1)-ax(n));end
if n<na %if last segment
    SegAng2=atan2(ay(n)-ay(n+1),ax(n)-ax(n+1));else
    SegAng2=atan2(ay(n-1)-ay(n),ax(n-1)-ax(n));end
%% reverse movement if too close
if abs(abs(SegAng1-br(n,1))-pi) <pi/6, br(n,2)=-1* br(n,2); br(n,4)=1; end
if abs(abs(SegAng2-br(n,1))-pi) <pi/6, br(n,2)=-1* br(n,2); br(n,4)=0; end
if abs(abs(SegAng1-bl(n,1))-pi) <pi/6, bl(n,2)=-1* bl(n,2); br(n,4)=1; end
if abs(abs(SegAng2-bl(n,1))-pi) <pi/6, bl(n,2)=-1* bl(n,2); br(n,4)=0; end



end %check all legs






%% move legs    
for n=1:na
    br(n,1)=br(n,1)+br(n,2);
    bl(n,1)=bl(n,1)+bl(n,2);
end    
    
%% draw legs
for n = 1 : na %run segments
        for s=1:br(n,3) %run length
            %% right leg
            y=ay(n)+sin(br(n,1))*s;
            x=ax(n)+cos(br(n,1))*s;
            field(round(y),round(x))=pcolor-br(n,4)*5;
            %%left leg
            y=ay(n)+sin(bl(n,1))*s;
            x=ax(n)+cos(bl(n,1))*s;
            field(round(y),round(x))=pcolor-br(n,4)*5;
end,end


%% Draw centipede
for n=1:na
   field(round(ay(n)),round(ax(n)))=acolor; 
end


% Display
subplot(8,1,1:7)
image(field),pause(.01)
subplot(8,1,8)
image(1:255)

end %rep
'stop'