% process centric arbor growth
'start'
clf
%% Process Design
% pro(ID,measures)
    %measures>> 1=xorigin,2=yorigin,3=zorigin,4=xvector,
    %5=yvector, %6=zvector,7=length, 8=branchnum
%branch(parentID,OffspringID,parentlength)

%user variables
extc=[3; 3; 3; 3];
ret=[3; 3; 2; 3];
ext=extc;
ratenew=[.02; .02; .02; .02];
reps=500;
fieldx=70;
fieldy=70;
fieldz=120;
toobig=1000; %point at which extension does not suffer the effects of feedback
feedback=1;
iplinl=61;
onoff=81;
iplgcl=100;
cells=8;

for cell=1:cells %repeat experiment
 clear pro branch  
%system variables
num=4;
bnum=0;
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


for rep=1:reps
for i=1:num
    if pro(i,7)>0
        if pro(i,3)<iplinl,layer=1; elseif pro(i,3)<onoff,layer=2;%find layer
        elseif pro(i,3)<iplgcl, layer=3; else layer=4;end %find layer
      if i>4 %branches only
        pro(i,7)=pro(i,7)+rand*ext(layer)-rand*ret(layer); %extend and retract
        orig=branch(branch(:,1)==i,3); %find position of all branch points
        if pro(i,7)<max(orig),pro(i,7)=max(orig); end %set length to last branch point
        if pro(i,7)<0,pro(i,:)=0;branch(branch(:,2)==i)=0;end %zero out dead processes
      end %if branch
    sprout=fix(rand*ratenew(layer)*2*pro(i,7)+0.5); %find num new sprouts
    pro(i,8)=pro(i,8)+sprout; %add branches
    for s=1:sprout
        num=num+1;
        olength=rand*pro(i,7); %finds newposition
        pro(num,1)=pro(i,1)+pro(i,4)*olength;
        pro(num,2)=pro(i,2)+pro(i,5)*olength;
        pro(num,3)=pro(i,3)+pro(i,6)*olength;
        check=0;
        if pro(i,4)==0, if rand>.5, check=1;pro(num,4)=fix(rand*2)*2-1;end;end
        if pro(i,5)==0,if check==0;if rand>.5, check=1; pro(num,5)=fix(rand*2)*2-1;end;end;end    
        if pro(i,6)==0,if check==0;  pro(num,6)=fix(rand*2)*2-1;end;end
        pro(num,7)=rand*ext(layer);pro(num,8)=0;
        bnum=bnum+1;
        branch(bnum,1)=i;branch(bnum,2)=num;branch(bnum,3)=olength;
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
subplot(1,cells,cell)
image(fieldmax')
pause(.1)
end % run reps

end % run experiment
'stop'
%%NOTES
%{
1-new branch vector excludes parent vector
2-branch points prevent further retraction
3-only branch origin is concidered so axial is actually 4 processes

%}