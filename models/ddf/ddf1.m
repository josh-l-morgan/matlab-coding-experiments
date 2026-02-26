

%%

levelC = 1/10;
levelX = 1.1;

dayC = 0.00075;
dayX = 1;

levels = [ 4 8 10 13];
levelNum = length(levels);
col = [(1:levelNum)'/levelNum (levelNum:-1:1)'/levelNum zeros(levelNum,1)]; 

clear tal
for level = 1:levelNum
    for day = 1:1500
        
    tal(level,day) = (levelC * levels(level)^ levelX) * (dayC * day^ dayX); 
        
    end
    
    plot(tal(level,:),'color',col(level,:));
    hold on
end

hold off

%%

dat = [8 1050 0.95; 
    13 350 0.375;
    4 1418 0.44];

