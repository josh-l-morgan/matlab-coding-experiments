%%explore a cell, its angles and lengths, by walking around on it

'start'
colormap gray(255)
maze=single(imread('cell.tif'));
maze=maze(800:1200,400:800);
%maze=imresize(maze,[500 500]);


mazeg=maze.^(1/2.5);
mazeg=mazeg*(255/max(mazeg(:)));
path=maze*0;


[ys,xs]=size(maze);
y=round(ys/4);x=round(xs/2);
buf=round(ys/200);
sig=mean(maze(:));
see=zeros(3);

%% Run maze
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
for i=1:100000
     
    %See which way is best
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    see=see*0; %clear see
    for r=-1:1,for u=-1:1
            ysee=y;xsee=x; %zero looking point
    for s=1:1000
         ysee=ysee+u;xsee=xsee+r;
         if r==0 & u==0, break,end
         if xsee<1 |ysee<1, break,end
         if xsee>xs |ysee >ys, break, end
         if maze(y,x)>=sig
            if maze(ysee,xsee)<sig,break,end
         end
         see(u+2,r+2)=see(u+2,r+2)+1-path(ysee,xsee)*.9;
         
            
     end %s
    end,end
    see(2,2)=-1000;   
    [ygo,xgo]=find(see==max(see(:)),1);
    ygo=ygo-2;xgo=xgo-2;
    moves=max(see(:));
    if maze(y,x)<=sig,moves=1;end %scoot if not on
    
    see
    %% Move
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    for g=1:moves
        x=x+xgo;
        y=y+ygo;
        path(y,x)=path(y,x)+1;
            %% Wall buffer
            xmin=round(max(x-buf,1));ymin=round(max(y-buf,1));
            ymax=round(min(ys,y+buf));xmax=round(min(xs,x+buf));

        %Draw image
        mazed=mazeg;
        subplot(2,1,1)
        for f=1:4
            blink=mod(f,2)*255;
            mazed(ymin:ymax,xmin:xmax)=blink;
            image(mazed),pause(.1)
        end
        subplot(2,1,2)
        image(path*100)
    end %end move
    
end %% end maze





'stop'