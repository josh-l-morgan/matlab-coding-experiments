'start'
for reps=1:100

%{
Cell info
1=disease state, 2=desirability, 3=compatibility
4=gender, 5=orientation, 6=standards, 7=partner, 8=promiscuity,9=desperation 
10=drive, 11=libido, 12=mobility

Desease options
1=latency, 2=lethality, 3=transmision

Seed
%}

%% Options
% node options
wsize=30;
iterations=20
% Display
%colormap(gray)

%% Generate node
node=zeros(wsize,wsize,12);
for y=1:wsize
    for x=1:wsize
        node(y,x,1)=rand*10;  node(y,x,2)=fix(rand*10)+1;  node(y,x,3)=fix(rand*10)+1;
        node(y,x,4)=fix(rand*2)+1;node(y,x,5)=fix(rand*10)+1;
        node(y,x,6)=fix(rand*10)+1; node(y,x,7)=0; node(y,x,8)=fix(rand*10)+1;
        node(y,x,9)=1; node(y,x,10)=fix(rand*10)+1; node(y,x,11)=0;
    end
end

%% seed desease
node(:,:,1)=node(:,:,1)>9;



%% Begin Spread
for i=1:iterations %iterations
    
for y=1:wsize,for x=1:wsize; %run each node
        node(y,x,11)=node(y,x,11)+1; %increase desperation
        if node(y,x,11)>= node(y,x,10)          
        for sy=y-node(y,x,9):y+node(y,x,9) %search for mate
            for sx=x-node(y,x,9):x+node(y,x,9)
                if sy > 0 & sy <= wsize & sx > 0 & sx <= wsize  %check within bounds
                    if ~(sy == y) | ~(sx ==x) %not self
              
                %% Mate?
                sexmatch1=0;sexmatch2=0; attraction1=0; attraction2=0;%set variables
                %check 1
                if node(y,x,5)<=8 & node(sy,sx,4)~node(y,x,4);sexmatch1=1;end %strait
                if node(y,x,5)==9 & node(y,x,4)==node(sy,sx,4);sexmatch1=1;end %gay
                if node(y,x,5)==10;sexmatch1=1;end %bi
                if node(y,x,11)>node(sy,sx,2);attraction1=1;end
                %check2
                if node(sy,sx,5)<=8 & node(y,x,4)~node(sy,sx,4);sexmatch1=1;end %strait
                if node(sy,sx,5)==9 & node(y,x,4)==node(y,x,4);sexmatch1=1;end %gay
                if node(sy,sx,5)==10;sexmatch2=1;end %bi
                if node(sy,sx,11)>node(y,x,2);attraction2=1;end
                %Mate
                if sexmatch1 + sexmatch2==2 & attraction1 + attraction2==2, 
                    node(y,x,1)=node(y,x,1)+node(sy,sx,1);
                    node(y,x,11)=0;
                end %mate	
                    end %check not self
                end %check within bounds
            end %seach sx
        end %search sy
        end % libido sufficient
    end %run x
end %run y

i        
image(node(:,:,1)*100)
pause(.01)
end %run itteration

end %end reps
'stop'