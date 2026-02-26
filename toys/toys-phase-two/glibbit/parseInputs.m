function[] =  parseInput(src,evt)


global userIn

key = evt.Key;
userIn.key = key;


switch key
    case 'a'
        userIn.auto = ~userIn.auto;
    case 'numpad1'
        userIn.d = 1;
    case 'numpad2'
        userIn.d = 2;
    case 'numpad3'
        userIn.d = 3;
    case 'numpad6'
        userIn.d = 4;
    case 'numpad9'
        userIn.d = 5;
    case 'numpad8'
        userIn.d = 6;
    case 'numpad7'
        userIn.d = 7;
    case 'numpad4'
        userIn.d = 8;
    case 'space'
        userIn.act = 'jump'
    case 'd'
        userIn.act = 'dig'
    case 'c'
        userIn.act = 'crawl'
    case 'f'
        userIn.act = 'freeze'
        
end




userIn