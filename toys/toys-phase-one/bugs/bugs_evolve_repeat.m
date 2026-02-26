'start'
%%bug:(register,infotype,bugnumber
%bug(infotype)=1=position,2=velocity,3=health,4=patience
%health: 


colormap hot
field=100;
food=zeros(field);
dis=zeros(field);
numbug=1;
register=4;
info=3;
bug=zeros(register,info,numbug);
abundance=1.004 %frequency of food
tire=.1 %health lost with each turn
foodvalue=10
days=200
num=zeros(days,2) %1=number of bugs that day, 2=average patience
count=0

while 1==1 %repeat

%give bugs starting values
for i=1:numbug
    bug(1,1,i)=fix(rand*(field-2))+1; %set position
    bug(2,1,i)=fix(rand*(field-2))+1;
    bug(1,2,i)=fix(rand*3)-1; %set direction
    bug(2,2,i)=fix(rand*3)-1;
    bug(1,3,i)=50; %set health
    bug(1,4,i)=500;%(i-1)*(2000/numbug); %set patience
end


%%start food
    for x=1:field 
        for y=1:field
            newfood(x,y)=fix(rand*1.1);
            food(x,y)=food(x,y)+newfood(x,y);
        end
    end %end grow food


for day=1:days %loop days
    %%grow food
    for x=1:field 
        for y=1:field
            newfood(x,y)=fix(rand*abundance);
            food(x,y)=food(x,y)+newfood(x,y);
        end
    end %end grow food
    
    for seconds=1:100 %loop seconds
        dis=food*10; %add food to field
        for B=1:numbug %run each bug
        
                     
        if bug(1,3,B)>100 %replicate 
            bug(1,3,B)=50;
            for findempty =1:numbug %check empties
                    if bug(1,1,findempty)==0
                        bug(:,:,findempty)=replicate(bug(:,:,B));
                        break
                    else
                        numbug=numbug+1;
                        bug(:,:,numbug)=replicate(bug(:,:,B));
                        break
                    end
            
            end
            
                        
        elseif bug(1,3,B)>0%alive
            %% eat
            bug(1,3,B)= bug(1,3,B)+ (food(bug(1,1,B),bug(2,1,B))*foodvalue);
            food(bug(1,1,B),bug(2,1,B))=0;
            
        %move bug
        bug(1,1,B)=bug(1,1,B)+bug(1,2,B);
        bug(2,1,B)=bug(2,1,B)+bug(2,2,B);
        bug(2,4,B)=bug(2,4,B)+1; %increase boredom
        bug(1,3,B)=bug(1,3,B)-tire; %tired of living

        %walls
        if bug(1,1,B)>field
            bug(1,1,B)=field;
            bug(:,2,B)=0;
        end
        if bug(2,1,B)>field
            bug(2,1,B)=field;
            bug(:,2,B)=0;
        end
        if bug(1,1,B)<1
            bug(1,1,B)=1;
            bug(:,2,B)=0;
        end
        if bug(2,1,B)<1
            bug(2,1,B)=1;
            bug(:,2,B)=0;
        end
       %end walls
        
        
       %keep moving
       if bug(1,2,B)==0 && bug(2,2,B)==0
            bug(1,2,B)=fix(rand*3)-1;
            bug(2,2,B)=fix(rand*3)-1;
       end 
       % give up on current velocity
       if bug(2,4,B)>bug(1,4,B)
            bug(1,2,B)=fix(rand*3)-1;
            bug(2,2,B)=fix(rand*3)-1;
            bug(2,4,B)=0; 
       end

       %update field
       dis(bug(1,1,B),bug(2,1,B))=10+bug(1,3,B);
                   
       else %if dead
          bug(:,:,B)=bug(:,:,B)*0;
          
       end %dead or alive
  end %end each bug
    subplot(3,1,1)
    image(dis.')
    pause(.01)
    % reset field
    dis=zeros(field);
end %end second
%%get stats for day
for B=1:numbug
    if bug(1,1,B)~=0
        num(day,1)=num(day,1)+1; %finds number of bugs
        num(day,2)=num(day,2)+bug(1,4,B); %finds total patience
    end
end
num(day,2)=num(day,2)/num(day,1);
day
num(day,2)
end %end day
count=count+1
final(count,2)=num(days,2)
subplot(3,1,2) 
plot(num(:,2))
subplot(3,1,3)
plot(final(:,2))
end
'stop'