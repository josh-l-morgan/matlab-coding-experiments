'start'
%%bug:(register,infotype,bugnumber)
%bug(infotype)=1=position,2=velocity,3=health,4=patience
        %5=race
%health: 1=current health 2=replication health
%while 1==1 %repeat

colormap colorcube
field=100;
food=zeros(field);
dis=ones(field)*57;
species=2; %species 1 = prey
numbug=species;
register=2;
info=3;
bug=zeros(register,info,numbug);
abundance=1.01 %frequency of food
tire=.1 %health lost with each turn
foodvalue=20
days=200
num=zeros(days,4,species) %1=number of bugs that day, 2=average patience
count=0
ChangeCost=.01

%give bugs starting values
for i=1:numbug
    bug(1,1,i)=fix(rand*(field-2))+1; %set position
    bug(2,1,i)=fix(rand*(field-2))+1;
    bug(1,2,i)=fix(rand*3)-1; %set direction
    bug(2,2,i)=fix(rand*3)-1;
    bug(1,4,i)=100;%(i-1)*(2000/numbug); %set patience
    bug(1,5,i)=i %set race
    bug(2,3,i)=50*bug(1,5,i); %set health
    bug(1,3,i)=100;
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
            if food(x,y)>1
                food(x,y)=1;
            end
        end
    end %end grow food
    
    for seconds=1:100 %loop seconds
        dis=57-(food*10); %add food to field

%%run each bug       
        for B=1:numbug %run each bug
         
         if bug(2,3,B)< 1 %if dead
              bug(:,:,B)=bug(:,:,B)*0;
           
         elseif bug(2,3,B)>bug(1,3,B) %replicate 
            bug(2,3,B)=bug(2,3,B)/2-bug(2,3,B)/10;
            copy=0;
            for findempty =1:numbug %check empties
                if bug(1,1,findempty)==0
                        bug(:,:,findempty)=replicate(bug(:,:,B));
                        copy=1;
                        break
                end
            end
            if copy==0
                numbug=numbug+1;
                bug(:,:,numbug)=replicate(bug(:,:,B));
            end
                    
        elseif bug(2,3,B)>1%alive
            %% eat
            if bug(1,5,B)==1
                bug(2,3,B)= bug(2,3,B)+ (food(bug(1,1,B),bug(2,1,B))*foodvalue);
                food(bug(1,1,B),bug(2,1,B))=0;
            else 
                bug=eatbug(bug,B,numbug);
            end
            
        %move bug
        bug(1,1,B)=bug(1,1,B)+bug(1,2,B);
        bug(2,1,B)=bug(2,1,B)+bug(2,2,B);
        bug(2,4,B)=bug(2,4,B)+1; %increase boredom
        bug(2,3,B)=bug(2,3,B)-tire; %tired of living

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
            bug(2,3,B)=bug(2,3,B)-ChangeCost;
       end 
       % give up on current velocity
       if bug(2,4,B)>bug(1,4,B)
            bug(1,2,B)=fix(rand*3)-1;
            bug(2,2,B)=fix(rand*3)-1;
            bug(2,4,B)=0; 
            bug(2,3,B)=bug(2,3,B)-ChangeCost;
       end

       %update field
       dis(bug(1,1,B),bug(2,1,B))=68-12*bug(1,5,B);
                          
       end %dead or alive
  end %end each bug
    subplot(2,1,1)
    image(dis.')
    pause(.01)
    % reset field
    dis=zeros(field);
end %end second
%%get stats for day
for B=1:numbug
      if bug(1,1,B)~=0 
        num(day,1,bug(1,5,B))=num(day,1,bug(1,5,B))+1; %finds number of bugs
        num(day,2,bug(1,5,B))=num(day,2,bug(1,5,B))+bug(1,4,B);%finds total patience
        num(day,3,bug(1,5,B))=num(day,3,bug(1,5,B))+bug(1,3,B);%find toatl health
      end
end


for i=1:species
num(day,2,i)=num(day,2,i)/num(day,1,i);
num(day,3,i)=num(day,3,i)/num(day,1,i);

subplot(6,2,6+i)
plot(num(:,1,i))
subplot(6,2,8+i)
plot(num(:,2,i))
subplot(6,2,10+i)
plot(num(:,3,i))
end


end %end day
%{
count=count+1
final(count,2)=num(days,2)
subplot(3,1,2) 
plot(num(:,2))
subplot(3,1,3)
plot(final(:,2))
end
%}
'stop'