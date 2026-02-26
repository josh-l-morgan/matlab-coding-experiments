function[] = displayTraits(traits)


for y = 1: size(traits,1);
    for x = 1: size(traits,2);
        
    butPos = startPos + shiftRight * xnum + shiftDown * ynum;
            set(handIt,'String',num2str(traits(y,x))); 

    end
end