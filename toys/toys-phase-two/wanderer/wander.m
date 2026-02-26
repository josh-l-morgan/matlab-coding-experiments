%wonderers
clear all
colormap gray(256)
wNum =1000;
fsize = 100;
Cfield = zeros(fsize,fsize,3,'uint8');
reps = 1000;

for i = 1:wNum
    share(i,i) = 100;
    
    x(i,1) = round(rand * fsize);
    y(i,1) = round(rand * fsize);
    z(i,1) = round(rand * fsize);
    %col(i,fix(rand*3)+1) = 256;
    col(i,1) = (x(i)/fsize)*256;
    col(i,2) = (y(i)/fsize)*256;
    col(i,3) = sqrt((y(i)-fsize/2)^2+(x(i)-fsize/2)^2)/(fsize/2)*256;
end
colSub = ones(wNum,1);

while 1
    movex = fix(rand(wNum,1) * 3)-1;
    movey = fix(rand(wNum,1) * 3)-1;
    
    %%
    x = x+movex;
    y = y+movey;
    x(x<1) = 1;
    x(x>fsize) = fsize;
    y(y<1) = 1;
    y(y>fsize) = fsize;
   
    
    %% find overlaps
    difx = repmat(x',wNum,1)- repmat(x,1,wNum);
    dify = repmat(y',wNum,1)- repmat(y,1,wNum);
    overlap = ~difx & ~dify;
    [A B] = find(overlap);
    C = A-B;
    A = A(C~=0);
    B = B(C~=0);
    if ~isempty(A)
        %U = unique(A);
        for u = 1:length(A)
            mergeCol = col(A(u),:) + col(B(u),:);
            mixCol = rand(1,3);
            col(A(u),:) = mergeCol .* mixCol;
            col(B(u),:) = mergeCol .* (1-mixCol);
        end %run U
    end %if there is an overlap
    
     Cfield = Cfield *0;
    for c = 1:3
        xyInd = sub2ind(size(Cfield),y,x,colSub* c);
        Cfield(xyInd) = col(:,c);
       % Cfield(fsize+2,1:wNum,:) = col;

    end
    image(Cfield),pause(.1)
    
    
    
end %repeat moves

