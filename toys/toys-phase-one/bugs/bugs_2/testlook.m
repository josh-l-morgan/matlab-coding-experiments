%function[bug]=look(bug,dis)
%%look for preditors and prey
direction=zeros(3)
d1=0
d2=0        %d1 d2 d3
d3=0        %d4    d5
d4=0        %d6 d7 d8
d5=0        
d6=0
d7=0
d8=0
dis=zeros(30)

for range=1:10 % expanding ring of looking
for xd = 1:(2*range+1)
    for yd =1:2
        x=15-range+xd-1
        y=15-range+(yd-1)*2*range
        
        %%divide into eight subregions
        if xd<=(2*range+1)/3 & yd==1 
        dis(x,y)=5;
        elseif xd<=(2*range+1)/3 & yd==2 
        dis(x,y)=10;
        elseif xd>((2*range+2))*2/3 &yd==1
            dis(x,y)=15;
        elseif xd>((2*range+2))*2/3 yd==2
            dis(x,y)=20; 
        elseif yd==1 
           dis(x,y)=25;
        else
            dis(x,y)=30;
        end

    end
end
for yd = 1:(2*range-1)
    for xd =1:2
        x=15-range+(xd-1)*2*range
        y=15-range+yd
      
         %%divide into eight subregions
        if yd<=(2*range)/3 & xd==1 
        dis(x,y)=5;
        elseif yd<=(2*range)/3 & xd==2 
        dis(x,y)=15;
        elseif yd>((2*range+1))*2/3 &xd==1
            dis(x,y)=10;
        elseif yd>((2*range+1))*2/3 xd==2
            dis(x,y)=20; 
        elseif xd==1 
           dis(x,y)=35;
        else
            dis(x,y)=40;
        end
        
       

    end
end

end
dis(15,15)=100
subplot(1,1,1)
image(dis.') 

pause(1)
