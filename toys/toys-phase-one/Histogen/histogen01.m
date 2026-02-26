%%cells(cell,branch,points,meas)
%%measures=y,x,rad,diam,branches,type
'start'
colormap colorcube
clear cell pro

%% User variables
branchprob1=.5;
seg=3;
%% System variables
fsize=200; field=zeros(fsize); cellgap=25;
numtoys=5; startcell=10; reps=30;
for i=1:numtoys,  [toy(:,:,i)]=toys(i); end
pronum=zeros(startcell,1);
dnum=zeros(startcell,1);

%%make green toy
toy2=toy(:,:,1);
toy2(toy2>0)=toy2(toy2>0)-6;
toy(:,:,6)=toy2;

%%make cells
cell(1,:)=[fsize/2,fsize/2-cellgap*startcell/4,0,1,10,1]; %define test cell
for i=2:startcell
    cell(i,:)=cell(1,:);
    cell(i,2)=cell(i,2)+(i-1)*cellgap-round(i/(startcell+1))*cellgap*startcell/2;
    cell(i,1)=cell(i,1)+cellgap*round(i/(startcell+1));
    if i>startcell/2,cell(i,6)=6;end
end

field=zeros(fsize)+57;
for rep=1:reps; %% RUN REPS %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
for c=1:size(cell,1)  %% RUN CELLS %%%%%%%%%%%%%%%%%%%%%%%%%%%%
 
    if pronum(c)<10,'bark'
    if rand<branchprob1 %if then make branch
        pronum(c)=pronum(c)+1; dnum(c,pronum(c))=1;r=rand*2*pi;
        pro(c,pronum(c),1,1)=cell(c,1)+cos(r)*seg;
        pro(c,pronum(c),1,2)=cell(c,2)+sin(r)*seg;
        pro(c,pronum(c),1,3)=r;
        pro(c,pronum(c),1,4)=.3;
        pro(c,pronum(c),1,5)=0;
        pro(c,pronum(c),1,6)=cell(c,6);
    end %make branch
    end %if no branches
    
    %%%%%%%%%%%%%Run Process %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%5555
    if pronum(c)>0,cpro=pro(c,:,:,:);end
    
    for p=1:pronum(c)
        dnum(c,p)=dnum(c,p)+1;dn=dnum(c,p);
        pro(c,p,dn,1)=pro(c,p,dn-1,1)+cos(pro(c,p,dn-1,3))*seg;
        pro(c,p,dn,2)=pro(c,p,dn-1,2)+sin(pro(c,p,dn-1,3))*seg;
        pro(c,p,dn,3)=pro(c,p,dn-1,3)+rand*.2-.1;
        pro(c,p,dn,4)=pro(c,p,dn-1,4)*.97; %size
        pro(c,p,dn,5)=0;
        pro(c,p,dn,6)=cell(c,6);
    end

    %%%%%%% Draw processes %%%%%%%%%%%%
    for p=1:pronum(c)
    for d=1:sum(pro(c,p,:,6)>0)
    %% Draw processes
    clear showsprite color
    type=cell(c,6);
    [showsprite(:,:),color(:,1)]=transform(toy(:,:,type),pro(c,p,d,1:2),pro(c,p,d,3),pro(c,p,d,4)); %transform sprite
    for i=1:size(showsprite,1) % draw sprite
        if showsprite(i,1)>1 & showsprite(i,2)>1 & showsprite(i,1)<fsize & showsprite(i,2)<fsize
            field(round(showsprite(i,1)),round(showsprite(i,2)))=color(i,1);
        end
    end %end draw processes
    end %do all dots
    end %do all processes
    
    
        
    %%%%%%%%%%%%%% Draw Stuff %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    
    %%Draw cells
    clear showsprite color
    type=cell(c,6);
    [showsprite(:,:),color(:,1)]=transform(toy(:,:,type),cell(c,1:2),cell(c,3),cell(c,4)); %transform sprite
    for i=1:size(showsprite,1) % draw sprite
        if showsprite(i,1)>1 & showsprite(i,2)>1 & showsprite(i,1)<fsize & showsprite(i,2)<fsize
           field(round(showsprite(i,1)),round(showsprite(i,2)))=color(i,1);
        end
    end %end draw cells

    
    
end

if mod(rep,3)==0, %image occasionally
image(field)
pause(.01)
end
end %reps

'stop'