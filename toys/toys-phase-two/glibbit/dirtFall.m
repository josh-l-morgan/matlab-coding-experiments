function[dirt dy dx] = dirtFall(dirt);


for x = 1:size(dirt,2);
    sumDirt = sum(dirt(:,x));
    dirt(:,x) = 0;
    dirt(1:sumDirt,x) = 1;
end
[dy dx] = find(dirt);
[dy idx ] = sort(dy,'ascend');
dx = dx(idx);
moved = 1
slope = 0;
while moved >0
    moved = 0;
    for i = 1:length(dy)
        try
            if ~dirt(dy(i)-1,dx(i))
                dirt(dy(i)-1,dx(i)) = 1;
                dirt(dy(i),dx(i)) = 0;
                moved = moved + 1;
                dy(i) = dy(i)-1;
                
            else
                shift = ceil(rand*2)*2-3;
                if ~dirt(dy(i)-1,dx(i)+shift)
                    dirt(dy(i)-1,dx(i)+shift) = 1;
                    dirt(dy(i),dx(i)) = 0;
                    dy(i) = dy(i)-1;
                    dx(i)  = dx(i) + shift;
                    
                end
            end
        end
        
    end
            image(flipud(dirt)*1000),pause(.01)

end
