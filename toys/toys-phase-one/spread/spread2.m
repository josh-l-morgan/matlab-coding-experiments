%% desease model with free nodes
'start'
%{ 
Node variables
1=ID, 2=age, 3=gender, 4=y position, 5= x position, 6=pregnancy,7=desease state
%}

%%Options
fsize=10;
colormap gray
iterations=100;
pmate=100; %sets percet probability of mating
transmit=50; %probablity of transmission for given mating
ptransmit=1; %percent transmitted upon transmission
progression=1.1; %rate at which desease progresses

%% Create Field.   field 2 is display, field 1 is a registry that retains identities.
field=zeros(fsize,fsize,2);
field(:,fix(fsize/2),:)=1;
field(fix(fsize/2),fix(fsize/2),:)=0;
display=zeros(fsize*2,fsize*2)


%% Start nodes
for n = 2:30
    node(n,1)=n;node(n,2)=1;node(n,3)=fix(rand*2)+1;node(n,4)=fix(rand*fsize)+1;
    node(n,5)=fix(rand*fsize)+1; node(n,6)=0; node(n,7)=rand*100;node(n,7)=node(n,7)>90;
    while node(n,5)==fix(fsize/2),node(n,5)=fix(rand*fsize)+1;end
end

for i=1:iterations
    
%% Run nodes
for n=2:10
    for chance=1:8
        movex=fix(rand*3)-1;movey=fix(rand*3)-1; %generate move
        posx=node(n,5)+movex;posy=node(n,4)+movey; %make trial position
        if posx>0 & posx<=fsize & posy>0 & posy <=fsize & field(posy,posx,1)==0
            field(node(n,4),node(n,5),1)=0; %clear old position
            field(posy,posx,1)=n; %enter new position
            node(n,4)=posy; node(n,5)=posx; %change node position           
            break
        end % if valid position
    end %chances


% Mate nodes
for sy =1:3, for sx=1:3, %search square
        if node(n,4) +sy -2 > 0 & node(n,4)+ sy-2 <= fsize & node(n,5)+sx-2 >1 & node(n,5)+sx-2 <= fsize 
             touch=field(node(n,4)+sy -2, node(n,5)+sx -2,1);
             if touch >= 2 %if touching conspecific
                 if ~(node(n,3)==node(n,touch)) & rand*100<pmate %if opposite sex
                 if rand*100<transmit, node(n,7)=node(n,7)+node(touch,7)*(ptransmit/100);end %transmit 1
                 if rand*100<transmit, node(touch,7)=node(touch,7)+node(n,7)*(ptransmit/100);end %transmit 1
                 end %if opposite sex
             end %conspecific
        end %within field
    end %sx
end %sy

%% Desease progression
node(n,7)=node(n,7)^progression;
     
end %run nodes

%enter nodes into field
for crapx=1:2,for crapy=1:2
for y=1:fsize, for x=1:fsize,if ~(field(y,x,2)==1),display(y+crapx-1,x+crapy-1)=0;end,end,end,end,end

for n= 2:10
    display(node(n,4)*2,node(n,5)*2)=node(n,7)*2+2; %display
end

image(display(:,:)*10)
pause(1)

end %iterations

'stop'