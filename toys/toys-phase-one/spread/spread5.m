%% desease model with free nodes
'start'
%{ 
Node variables
1=ID, 2=age, 3=gender, 4=y position, 5= x position, 6=pregnancy,7=desease state,8=immunity
%}

%%Options
fsize=40;
num=50; %starting nodes
seed=0; %number of nodes starting off with desease 
seedstrength=3; %strength of starting disease
colormap colorcube
iterations=100000;
pmate=50; %sets percet probability of mating
transmit=50; %probablity of transmission for given mating
ptransmit=5; %percent transmitted upon transmission
progression=1.015 ; %rate at which desease progresses (desease^rate each turn)
critical =1000; % desease level at which node dies
immune = .2; % range of natural immunity in the population (amnt desease removed per turn)
accuire = 1; % immune accuisition
ppreg=50; %probability of getting pregnant
mateage=15; %sexual maturity
dieage=750; %die of old age
gestation =3;%
ceiling = 200; %max number of individuals while still mating
reemerge = .5; %number of time per thousand moves that desease reemerges
inherit= 0; %percent of resistance inherited from mother



%% Create Field.   field 2 is display, field 1 is a registry that retains identities.
field=zeros(fsize,fsize);
field(:,fix(fsize/2))=1;
field(fix(fsize/2),fix(fsize/2))=0;
display=zeros(fsize*2,fsize*2);
node=zeros(10,8);

%% Start nodes
for n = 2:num
    node(n,1)=n;node(n,2)=fix(rand*dieage);node(n,3)=fix(rand*2)+1;node(n,4)=fix(rand*fsize)+1;
    node(n,5)=fix(rand*fsize)+1; node(n,6)=0; if n<=(seed+1),node(n,7)=seedstrength;end
    node(n,8)=rand*immune;
    while node(n,5)==fix(fsize/2),node(n,5)=fix(rand*fsize)+1;end
end

born=0;
count=0;
knock=0; % probe
for i=1:iterations
while 1==1 %sum(node(:,7))>0 %while some still diseased   
live=node(:,2)>0;
pop=sum(live(:))
sick=node(:,7)>0;
numsick=sum(sick(:));
PercentSick=numsick/pop*100
count=count+1
%born
%knock
knock=0;
born=0;

%% Run nodes
for n=2:num
    if node(n,2)>0 %if alive (age > 0)
    for chance=1:8 %move nodes
        movex=fix(rand*3)-1;movey=fix(rand*3)-1; %generate move
        posx=node(n,5)+movex;posy=node(n,4)+movey; %make trial position
        if posx>0 & posx<=fsize & posy>0 & posy <=fsize & field(posy,posx,1)==0
            field(node(n,4),node(n,5))=0; %clear old position
            if node(n,6)>=gestation% give birth
                for fnum=2:num, if node(fnum,2)==0;nnum=fnum;break,end,nnum=num+1;end %find empty slot.
                if nnum>num,num=nnum;end %increase num
                node(n,6)=0; node(nnum,:)=node(n,:);node(nnum,3)=fix(rand*2)+1;
                node(nnum,2)=1;node(nnum,8)=node(n,8)*(inherit/100);node(nnum,1)=nnum;
            end
            field(posy,posx)=node(n,1); %enter new position
            node(n,4)=posy; node(n,5)=posx; %change node position           
            break
        end % if valid position
    end %chances


  
% Mate nodes
if node(n,2)>= mateage %old enough                  
for sy =1:3, for sx=1:3, %search square
        if node(n,4) +sy -2 > 0 & node(n,4)+ sy-2 <= fsize & node(n,5)+sx-2 >1 & node(n,5)+sx-2 <= fsize 
             touch=field(node(n,4)+sy -2, node(n,5)+sx -2);
             if touch >= 2 & node(touch,2)>0 %if touching live conspecific
               knock=knock+1; 
                 if ~(node(n,3)==node(touch,3)) & rand*100<pmate & node(touch,2)>=mateage %if opposite sex and old enough
                 if rand*100<transmit, node(n,7)=node(n,7)+(node(touch,7)*(ptransmit/100));end %transmit 1
                 if rand*100<transmit, node(touch,7)=node(touch,7)+(node(n,7)*(ptransmit/100));end %transmit 1
                 if  rand*100<=ppreg,if node(n,3)<node(touch,3), node(touch,6)=1;else,node(n,6)=1;end,end %get pregnant
                            
                 end %if opposite sex
             end %conspecific
        end %within field
    end %sx
end %sy
end %check age
 
if pop>ceiling, node(n,6)=0;end %abort if pop > ceiling

node(n,2)=node(n,2)+1; %age node
if node(n,2)>dieage*dieage*rand,
    node(n,2)=0;
    field(node(n,4),node(n,5))=0;
    node(n,2)=0; node(n,4)=1;node(n,5)=1;
end %die of old age
if node(n,6)>0, node(n,6)=node(n,6)+1;end %gestate

%% Desease progression
node(n,7)=node(n,7)^progression;
if rand*1000 <= reemerge, node(n,7)=node(n,7)+seedstrength;end %disease reemerges
if node(n,7)>0, node(n,7)=node(n,7)-node(n,8); end %amnt of disease removed per turn
if node(n,7)<=0,node(n,7)=0;end %min disease
node(n,8)=node(n,8)+ node(n,8)*(node(n,7)>0)*accuire;
if node(n,7)>critical %die
    field(node(n,4),node(n,5))=0;
    node(n,2)=0; node(n,4)=1;node(n,5)=1;
end %die if critical  (and clear disease)


end % end if age >0     

end %run nodes



%Display
for y=1:fsize, for x=1:fsize,for crapx=1:2,for crapy=1:2 %run every display square
if field(y,x)==1,display(y*2-crapy+1,x*2-crapx+1)=1;
else, display(y*2-crapy+1,x*2-crapx+1)=(field(y,x)>=2)*2;
    if display(y*2-crapy+1,x*2-crapx+1)==0,display(y*2-crapy+1,x*2-crapx+1)=57; end
end,end,end,end,end
%enter node info
for n=2:num
display(node(n,4)*2-1,node(n,5)*2)=(node(n,3)-1)*9 +25;  %show gender  
display(node(n,4)*2,node(n,5)*2-1)=50-(node(n,7)>0)*6;
if node(n,2)>0,display(node(n,4)*2,node(n,5)*2)=39+(node(n,7)/critical)*6;%show desease state
else,  display(node(n,4)*2,node(n,5)*2)=100; display(node(n,4)*2,node(n,5)*2-1)=44;end %show dead
display(node(n,4)*2-1,node(n,5)*2-1)=45+((node(n,8)/((critical/1000)^progression))*6);
end
        

image(display(:,:))
pause(.1)
end %while disesed
end %iterations

'stop'