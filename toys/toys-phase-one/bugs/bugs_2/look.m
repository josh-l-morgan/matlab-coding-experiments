function[bug]=look(bug,dis)
%%look for preditors and prey

found=0;
food=0;
count=0;
newxv=0;
newyv=0;
choice=0;
direction=zeros(3); %recored of values
newdir=ones(5); % new directions
%   1,1  1,2  1,3
%   2,1  2,2  2,3
%   3,1  3,2  3,3



[xdis,ydis]=size(dis);
%bug(1,1,7)=2;
%dis=[1 2 3 4 5; 6 7 8 9 10; 11 12 13 14 15; 16 17 18 19 20; 21 22 23 24 25]

for range=1:bug(1,1,7) % expanding ring of looking

    for xd = 1:(2*range+1)
        for yd =1:2
        x=bug(1,2,1)-range+xd-1;
        y=bug(1,1,1)-range+(yd-1)*2*range;
        
        if x>=1 & x<=xdis & y>=1 & y<=ydis; %check for in bounds
        %%divide into eight subregions
        
            if xd<=(2*range+1)/3 & yd==1 ;
                direction(1,1)=value(direction(1,1),dis(y,x),bug(1,1,3));
                %dis(y,x)=11;
            elseif xd<=(2*range+1)/3 & yd==2 ;
                direction(3,1)=value(direction(3,1),dis(y,x),bug(1,1,3));
                %dis(y,x)=31;
            elseif xd>((2*range+2))*2/3 &yd==1;
                direction(1,3)=value(direction(1,3),dis(y,x),bug(1,1,3));
                %dis(y,x)=13;
            elseif xd>((2*range+2))*2/3 yd==2;
                direction(3,3)=value(direction(3,3),dis(y,x),bug(1,1,3)); 
                %dis(y,x)=33;
            elseif yd==1 ;
               direction(1,2)=value(direction(1,2),dis(y,x),bug(1,1,3));
                %dis(y,x)=12;
            elseif yd==2;
                direction(3,2)=value(direction(3,2),dis(y,x),bug(1,1,3));
                %dis(y,x)=32;
            end;
        
        end %end in bounds
        end

    end

for yd = 1:(2*range-1);
    for xd =1:2;
        x=bug(1,2,1)-range+(xd-1)*2*range;
        y=bug(1,1,1)-range+yd;
     
        if x>=1 & x<=xdis & y>=1 & y<=ydis; %check for in bounds 
        %%divide into eight subregions
        if yd<=(2*range)/3 & xd==1 ;
            direction(1,1)=value(direction(1,1),dis(y,x),bug(1,1,3));
        elseif yd<=(2*range)/3 & xd==2 ;
            direction(1,3)=value(direction(1,3),dis(y,x),bug(1,1,3)); 
        elseif yd>((2*range+1))*2/3 &xd==1;
            direction(3,1)=value(direction(3,1),dis(y,x),bug(1,1,3));
        elseif yd>((2*range+1))*2/3 xd==2;
            direction(3,3)=value(direction(3,3),dis(y,x),bug(1,1,3));
        elseif xd==1 ;
            direction(2,1)=value(direction(2,1),dis(y,x),bug(1,1,3));
            %dis(y,x)=21;
        else
            direction(2,3)=value(direction(2,3),dis(y,x),bug(1,1,3));
            %dis(y,x)=23;
        end
        end %end in bounds check
end
end %end yscan

%% check for preditors and food
for y = 1:3
    for x=1:3
        if direction(y,x)==2
            newdir(y:y+2,x:x+2)=0;
            found=1;
        end
    end
end

for y = 1:3
    for x=1:3
        if direction(y,x)==1
            newdir(y+1,x+1)=newdir(y+1,x+1)*11;
            found=1;
        end
    end
end
D=sum(newdir(2:4,2:4));
T=sum(D); %find majic sum
food=fix(T/10);
nofood=T-(food*10);


if found==1 %if you find food or preditor, stop looking
    break
end
end %end search

if found ==1
if food>0
choice=fix(rand*food)+1;
    for x = 2:4
        for y=2:4
            if newdir(y,x)>10
                count=count+1;
                if count==choice
                    newxv=x-3;
                    newyv=y-3;
                end
            end
        end
    end
    else 
    choice=fix(rand*nofood)+1;
    for x = 2:4
        for y=2:4
            if newdir(y,x)>0
                count=count+1;
                if count==choice
                    newxv=x-3;
                    newyv=y-3;
                end
            end
        end
    end
end %if found

bug(1,1,2)=newyv;
bug(1,2,2)=newxv;
end