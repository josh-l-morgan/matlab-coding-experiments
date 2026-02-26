% process centric arbor growth
'start'
%% Process Design
% pro(ID,measures)
    %measures>> 1=xorigin,2=yorigin,3=zorigin,4=xvector,
    %5=yvector, %6=zvector,7=length, 8=branchnum
%branch(parentID,OffspringID,parentlength)

%user variables
extc=[3; 3; 3; 3];
ret=[3; 3; 2; 3]; %on is stabilized
ext=extc;
ratenew=[.02; .02; .02; .02];
reps=100;
fieldx=70;
fieldy=70;
fieldz=120; 
toobig=300; %point at which extension does not suffer the effects of feedback
feedback=1;
iplinl=61;
onoff=81;
iplgcl=101;
cells=8;
frames=8;

while 1==1,%do forever
for cell=1:cells %repeat experiment
 clear pro branch  
%system variables
num=4;
bnum=3;
branch=zeros(100,3);
backg=zeros(fieldx,fieldz); %make background
backg(:,iplinl:onoff)=6; %draw OFF
backg(:,onoff:iplgcl)=12; %draw ON


%Create axial process
pro(1:4,1)=0;pro(1:4,2)=0;pro(1:4,3)=0;pro(1:4,4)=0;
pro(1:4,5)=0;pro(1:4,6)=1;pro(1:4,7)=iplinl-.001;pro(1:4,8)=0;
pro(2,3)=iplinl;pro(2,7)=onoff-iplinl-.001;
pro(3,3)=onoff;pro(3,7)=iplgcl-onoff-.001;
pro(4,3)=iplgcl;pro(4,7)=fieldz-iplgcl-.001;
branch(1,1)=1;branch(1,2)=2; branch(1,3)=iplinl-.001;
branch(2,1)=2;branch(2,2)=3; branch(2,3)=onoff-iplinl-.001;
branch(3,1)=3;branch(3,2)=4; branch(3,3)=iplgcl-onoff-.001;

for rep=1:reps
for i=1:num
    if pro(i,7)>0
        depth=pro(i,3)+pro(i,7)*pro(i,6); %find tip depth
        if depth<iplinl,layer=1; elseif depth<onoff,layer=2;%find layer
        elseif depth<iplgcl, layer=3; else layer=4;end %find layer
      %if i>4 %branches only
        pro(i,7)=pro(i,7)+rand*ext(layer)-rand*ret(layer); %extend and retract
        orig=branch(branch(:,1)==i,3); %find position of all branch points
        if pro(i,7)<max(orig),pro(i,7)=max(orig); end %set length to last branch point
        if pro(i,7)<0,pro(i,:)=0;branch(branch(:,2)==i)=0;end %zero out dead processes
      %end %if branch
    sprout=fix(rand*ratenew(layer)*2*pro(i,7)+0.5); %find num new sprouts
    pro(i,8)=pro(i,8)+sprout; %add branches
    for s=1:sprout
        num=num+1; new=num; %allocate new spot
        for find0=1:num-1,if pro(find0,7==0), new=find0; num=num-1; break, end,end%find dead process
        olength=rand*pro(i,7); %finds newposition
        pro(new,1)=pro(i,1)+pro(i,4)*olength;
        pro(new,2)=pro(i,2)+pro(i,5)*olength;
        pro(new,3)=pro(i,3)+pro(i,6)*olength;
        check=0;
        if pro(i,4)==0, if rand>.5, check=1;pro(new,4)=fix(rand*2)*2-1;end;end
        if pro(i,5)==0,if check==0;if rand>.5, check=1; pro(new,5)=fix(rand*2)*2-1;end;end;end    
        if pro(i,6)==0,if check==0;  pro(new,6)=fix(rand*2)*2-1;end;end
        pro(new,7)=rand*ext(layer);pro(new,8)=0;
        bnum=bnum+1; bnew=bnum; %allocate new branch spot
        for find0=1:bnum-1,if branch(find0,1==0), bnew=find0; bnum=bnum-1;break,end,end%find dead process
        branch(bnew,1)=i;branch(bnew,2)=num;branch(bnew,3)=olength;
    end %end sprouting
    end %if alive
end % run num changes

%% reasses measures given arbor size
totlength=sum(pro(:,7)); %find arbor size
ext=extc-((totlength-toobig)/toobig)*feedback; 
if ext<0,ext=0;end %min extension



%draw field
field=zeros(fieldx,fieldy,fieldz); %blank field
for i=1:num
    for l=1:fix(pro(i,7))
        if fix(pro(i,1)+pro(i,4)*l+fieldx/2+.5)>0 & fix(pro(i,1)+pro(i,4)*l+fieldx/2+.5)<=fieldx,
            if fix(pro(i,2)+pro(i,5)*l+fieldy/2+.5)>0 &fix(pro(i,2)+pro(i,5)*l+fieldy/2+.5)<=fieldy;
            if fix(pro(i,3)+pro(i,6)*l+.5)>0 & fix(pro(i,3)+pro(i,6)*l+.5)<=fieldz;
                field(fix(pro(i,1)+pro(i,4)*l+fieldx/2+.5),fix(pro(i,2)+pro(i,5)*l+fieldy/2+.5),fix(pro(i,3)+pro(i,6)*l+.5))=1;
            end,end,end, %end if in field range
    end %run length
end %run all proceses

%Image field (max intensity projection)
fieldmax=sum(field,1);
fieldmax(fieldmax>0)=fieldmax(fieldmax>0)+30;
fieldmax=shiftdim(fieldmax,1);
fieldmax(fieldmax==0)=backg(fieldmax==0); %add background
subplot(2,cells,cell)
image(fieldmax')
if mod(rep,fix(reps/frames))==0,
subplot(2,cells,cells+rep/fix(reps/frames)),image(fieldmax'),end 
pause(.01)
end % run reps
pause(3)
end % run experiment
end % do forever
'stop'
%%NOTES
%{
1-new branch vector excludes parent vector
2-branch points prevent further retraction
3-only branch origin is concidered so axial is actually 4 processes

%}