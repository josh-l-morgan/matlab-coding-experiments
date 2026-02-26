'start'
%%bug:(register,infotype,bugnumber)
%bug(infotype)=1=position,2=velocity,3=species,4=health,5=generation/age
        %6=wait %7=how far do you see,8=family
%health: 1=current health 2=replication health
%while 1==1 %repeat

colormap colorcube
field=50;
food=zeros(field);
dis=ones(field)*57;
vis=dis
species=2; %species 1 = prey 
numbug=species; 
register=4;
info=6;
bug=zeros(numbug,register,info);
abundance=1.01 %frequency of food
tire=.3 %health lost with each turn
foodvalue=20
days=200
num=zeros(days,8,species) %1=number of bugs that day, 2=average patience
count=0
hell=.01; % sets amount of energy lost each second.
killer=0;
countSeconds = 0;
%give bugs starting values
for i=1:numbug
    bug(i,1,1)=fix(rand*(field-2))+1; %set position
    bug(i,2,1)=fix(rand*(field-2))+1;
    bug(i,1,2)=fix(rand*3)-1; %set direction
    bug(i,2,2)=fix(rand*3)-1;
    bug(i,1,5)=1;%generation
    bug(i,1,3)=i %set race
    bug(i,2,4)=1500-500*i; %set health
    bug(i,1,4)=100; %set reproduction level
    bug(i,1,6)=0; %set wait
    bug(i,1,7)=15; %see preditor + prey
    bug(i,1,8)=1; %standard of recognition
    bug(i,2:4,8)=1000; %pheromones
  end

%%start food
    for x=1:field 
        for y=1:field
            newfood(x,y)=fix(rand*abundance);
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
    
    for seconds=1:20 %loop seconds
        
%        dis=57-(food*10); %add food to field
        for x=1:field
            for y=1:field
                if vis(y,x)==57
                    vis(y,x)=57-food(y,x)*10;
                end
            end
        end
                    

%%run each bug       
        for B=1:numbug %run each bug
             bug(B,2,4)=bug(B,2,4)-hell;
         if bug(B,2,4)< 1 & bug(B,1,1)~=0%if dead
             vis(bug(B,1,1),bug(B,2,1))=57; %erase previous
             bug(B,:,:)=bug(B,:,:)*0;
           
         elseif bug(B,2,4)>bug(B,1,4) %replicate 
            bug(B,2,4)=bug(B,2,4)/2-bug(B,2,4)/10;
            copy=0;
            for findempty =1:numbug %check empties
                if bug(findempty,1,1)==0
                        bug(findempty,:,:)=replicate(bug(B,:,:));
                        copy=1;
                        break
                end
            end
            if copy==0
                numbug=numbug+1;
                bug(numbug,:,:)=replicate(bug(B,:,:));
            end
                    
        elseif bug(B,2,4)>10%alive
                         
        %move bug
        %save present position
            bug(B,3,1)=bug(B,1,1);
            bug(B,4,1)=bug(B,2,1);
        
        
        bug(B,2,6)=bug(B,2,6)+1; %add value to wait
        if bug(B,2,6)>bug(B,1,6)
            bug(B,:,:)=look(bug(B,:,:),vis);%look for food and preditor
            bug(B,1,1)=bug(B,1,1)+bug(B,1,2);
            bug(B,2,1)=bug(B,2,1)+bug(B,2,2);
            bug(B,2,4)=bug(B,2,4)-tire; %tired of living
            bug(B,2,6)=0; %reset wait
               
        %walls
        if bug(B,1,1)>field
            bug(B,1,1)=field;
            bug(B,:,2)=0;
        end
        if bug(B,2,1)>field
            bug(B,2,1)=field;
            bug(B,:,2)=0;
        end
        if bug(B,1,1)<1
            bug(B,1,1)=1;
            bug(B,:,2)=0;
        end
        if bug(B,2,1)<1
            bug(B,2,1)=1;
            bug(B,:,2)=0;
        end
       %end walls
                
       %keep moving 
       if bug(B,1,2)==0 && bug(B,2,2)==0
            bug(B,1,2)=fix(rand*3)-1;
            bug(B,2,2)=fix(rand*3)-1;
       end 
      
        end %wait
       
       %% eat
            if vis(bug(B,1,1),bug(B,2,1))~= 57 %if there is something there
             if bug(B,1,3)==1
                bug(B,2,4)= bug(B,2,4)+ (food(bug(B,1,1),bug(B,2,1))*foodvalue);
                food(bug(B,1,1),bug(B,2,1))=0;
            else 
                bug=eatbug(bug,B,numbug,killer);
             end
            end %end check position
  
            
       %update field  
%       dis(bug(B,1,1),bug(B,2,1))=68-12*bug(B,1,3);
         
            vis(bug(B,3,1),bug(B,4,1))=57; %erase previous
            vis(bug(B,1,1),bug(B,2,1))=68-12*bug(B,1,3);
              
            end %dead or alive
            bug(B,2,5)=bug(B,2,5)+1; %increase age
            if bug(B,2,5)==900 %die of old age
                bug(B,2,4)=0;
               end
        end %end each bug
    subplot(2,1,1)
    image(vis)
    countSeconds = countSeconds + 1;
    if countSeconds > 1000
    allVis(:,:,countSeconds) = vis;
    
    end
    pause(.002)
end %end second


%%get stats for day
for B=1:numbug
      if bug(B,1,1)~=0 
        num(day,1,bug(B,1,3))=num(day,1,bug(B,1,3))+1; %finds number of bugs
        num(day,4,bug(B,1,3))=num(day,2,bug(B,1,3))+bug(B,1,4);%finds total health
        num(day,5,bug(B,1,3))=num(day,3,bug(B,1,3))+bug(B,1,5);%find toatl generation
        num(day,6,bug(B,1,3))=num(day,4,bug(B,1,3))+bug(B,1,6);%find wait
        num(day,7,bug(B,1,3))=num(day,5,bug(B,1,3))+bug(B,1,7);%find see
        num(day,8,bug(B,1,3))=num(day,6,bug(B,1,3))+bug(B,1,8);%find family
      end
end

for i=1:species %find values and plot
    num(day,4,i)=num(day,4,i)/num(day,1,i);
    num(day,5,i)=num(day,5,i)/num(day,1,i);
    num(day,6,i)=num(day,6,i)/num(day,1,i);
    num(day,7,i)=num(day,7,i)/num(day,1,i); 
    num(day,8,i)=num(day,8,i)/num(day,1,i); 
    
    subplot(8,2,8+i)
    plot(num(:,1,i))
    subplot(8,2,10+i)
    plot(num(:,6,i))
    subplot(8,2,12+i)
    plot(num(:,7,i))
    subplot(8,2,14+i)
    plot(num(:,8,i))
end

end %end day

'stop'


%{
things to do
 only eat when someone is there?
%}