

board = flipud([
    100 100 0 4;
    3 0 4 0;
    0 3 0 3;
    2 0 2 0;
    0 3 0 2;
    2 0 2 0;
    0 1 0 1;
    1 0 1 0]);

dir1 = flipud([
      0 0 0 0
      0 0 0 1 
      1 0 0 0 
      0 0 0 1
      1 0 0 0
      0 0 0 1
      1 0 0 0
      0 0 0 1]);
      
dir2 = flipud([
        0 0 -1 -1;
        1 1 1 1;
        -1 -1 -1 -1;
        1 1 1 1;
        -1 -1 -1 -1;
        1 1 1 1;
        -1 -1 -1 -1;
        1 1 1 1]);
    
    
    
    
    players = 3;
    playPos = ones(players,2);
    
    win = 0;
    while win == 0
        pause(.3)
        
        for p = 1:players
            
            roll = sum(floor(rand(4,1)*2));
            
            bNum = board(playPos(p,1),playPos(p,2));
            if bNum % if in prison
                if bNum == roll
                    stepSize = 0.1;
                    for s = 0 : stepSize :1

                    playPos(p,1) = playPos(p,1) + dir1(playPos(p,1),playPos(p,2))* stepSize;                   
                    playPos(p,2) = playPos(p,2) + dir2(playPos(p,1),playPos(p,2)) * stepSize;    
                        escapeBoard(board,playPos)
                    end
                end
            else % if not in prison
                for r = 1:roll
                    playPos(p,1) = playPos(p,1) + dir1(playPos(p,1),playPos(p,2));                    
                    playPos(p,2) = playPos(p,2) + dir2(playPos(p,1),playPos(p,2)); 
                    escapeBoard(board,playPos)
                    if  board(playPos(p,1),playPos(p,2)) == 100;
                        disp(sprintf('player %d wins',p))
                        win = 1;
                        break
                    end
                end
            end
           
            
        end
    end
    
    
        