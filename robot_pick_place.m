clc;
clear;
close all;

%% INDUSTRIAL ROBOT PICK AND PLACE CELL

L1 = 0.55;
L2 = 0.45;
shoulderZ = 0.45;

HOME  = [0.45 0.00 0.65];
PICK  = [0.55 0.25 0.22];

% Corrected placement height
PLACE = [-0.55 0.45 0.37];

objectPick  = [PICK(1) PICK(2) 0.05];
objectPlace = [PLACE(1) PLACE(2) 0.14];

%% FIGURE

figure('Name','Industrial Robotic Pick and Place Cell',...
'Color',[0.92 0.92 0.92],...
'Position',[50 50 1400 850]);

%% CONVEYOR OBJECT FEEDING

disp('Conveyor Starting...');

conveyorStart = [0.98 0.25 0.05];

animateConveyor(conveyorStart,objectPick,40,...
HOME,objectPick,L1,L2,shoulderZ);

disp('Object Reached Pick Position');

%% APPROACH OBJECT

animatePath(HOME,PICK+[0 0 0.20],35,false,...
objectPick,L1,L2,shoulderZ);

%% APPROACH DOWN

animatePath(PICK+[0 0 0.20],PICK,20,false,...
objectPick,L1,L2,shoulderZ);

%% GRIPPER CLOSE

for k = 1:12

gap = 0.10-k*0.007;

drawRobot(PICK,gap,true,objectPick,...
    L1,L2,shoulderZ,k*0.12);

pause(0.04);

end

disp('OBJECT PICKED');

%% LIFT OBJECT

liftPosition = PICK+[0 0 0.30];

animatePath(PICK,liftPosition,25,true,...
objectPick,L1,L2,shoulderZ);

%% MOVE OBJECT TO PALLET

placeLift = PLACE+[0 0 0.30];

animatePath(liftPosition,placeLift,60,true,...
objectPick,L1,L2,shoulderZ);

%% LOWER OBJECT ON PALLET

animatePath(placeLift,PLACE,25,true,...
objectPick,L1,L2,shoulderZ);

%% GRIPPER RELEASE

for k = 1:12

gap = 0.016+k*0.007;

drawRobot(PLACE,gap,false,objectPlace,...
    L1,L2,shoulderZ,k*0.12);

pause(0.04);

end

disp('OBJECT PLACED ON PALLET');

%% RETURN HOME

animatePath(PLACE,HOME,45,false,...
objectPlace,L1,L2,shoulderZ);

disp('PICK AND PLACE COMPLETED');

%% =========================================
%% CONVEYOR ANIMATION
%% =========================================

function animateConveyor(startPos,endPos,steps,...
robotPos,obj,L1,L2,shoulderZ)

for i = 1:steps

    t = i/steps;

    currentObject = startPos+(endPos-startPos)*t;

    drawRobot(robotPos,0.10,false,...
        currentObject,L1,L2,shoulderZ,i*0.20);

    pause(0.04);

end

end

%% =========================================
%% ROBOT PATH ANIMATION
%% =========================================

function animatePath(startPos,endPos,steps,carrying,...
obj,L1,L2,shoulderZ)

for i = 1:steps

    t = i/steps;

    current = startPos+(endPos-startPos)*t;

    drawRobot(current,0.016,carrying,...
        obj,L1,L2,shoulderZ,i*0.12);

    pause(0.035);

end

end

%% =========================================
%% ROBOT + INDUSTRIAL CELL
%% =========================================

function drawRobot(tool,gap,carrying,obj,...
L1,L2,shoulderZ,beltPhase)

cla;
hold on;
grid on;
axis equal;

xlim([-1.1 1.1]);
ylim([-1.1 1.1]);
zlim([0 1.5]);

view(135,25);

xlabel('X (m)');
ylabel('Y (m)');
zlabel('Z (m)');

title('INDUSTRIAL ROBOTIC PICK AND PLACE CELL');

%% FLOOR

[X,Y] = meshgrid(-1:0.1:1,-1:0.1:1);

surf(X,Y,zeros(size(X)),...
    'FaceColor',[0.55 0.55 0.55],...
    'EdgeColor','none');

%% CELL PLATFORM

drawBox([0 0 -0.035],[1.9 1.8 0.07],...
    [0.35 0.35 0.38]);

%% CONVEYOR BELT

drawBox([0.55 0.25 -0.035],[1.0 0.42 0.07],...
    [0.12 0.12 0.12]);

%% MOVING BELT INDICATORS

for k = 0:10

    bx = 0.08 + mod(k*0.09+beltPhase,0.94);

    plot3([bx bx],[0.07 0.43],[0.045 0.045],...
        'w-','LineWidth',2);

end

%% CONVEYOR ROLLERS

for x = linspace(0.08,1.02,13)

    [Xr,Yr,Zr] = cylinder(0.035,20);

    Xr = Xr*0.035+x;
    Yr = Yr*0.21+0.25;
    Zr = Zr*0.07-0.035;

    surf(Xr,Yr,Zr,...
        'FaceColor',[0.55 0.55 0.55],...
        'EdgeColor','none');

end

%% CONVEYOR SIDE FRAMES

drawBox([0.55 0.03 0.02],[1.0 0.04 0.10],...
    [0.2 0.2 0.2]);

drawBox([0.55 0.47 0.02],[1.0 0.04 0.10],...
    [0.2 0.2 0.2]);

%% CONVEYOR MOTOR

drawBox([1.08 0.25 0.02],[0.15 0.16 0.16],...
    [0.1 0.25 0.65]);

text(0.55,0.25,0.18,'CONVEYOR BELT',...
    'HorizontalAlignment','center',...
    'FontWeight','bold');

%% OUTPUT WOODEN PALLET

drawBox([-0.55 0.45 0.025],[0.42 0.38 0.05],...
    [0.45 0.25 0.10]);

drawBox([-0.55 0.45 0.07],[0.40 0.36 0.04],...
    [0.65 0.40 0.15]);

text(-0.55,0.45,0.18,'OUTPUT PALLET',...
    'HorizontalAlignment','center',...
    'FontWeight','bold');

%% TRANSPARENT SAFETY ENCLOSURE

fenceColor = [0.1 0.7 0.9];

drawTransparentBox([0 0.85 0.55],...
    [1.9 0.035 1.1],fenceColor);

drawTransparentBox([-0.95 0.35 0.55],...
    [0.035 1.0 1.1],fenceColor);

%% SAFETY FENCE SUPPORTS

for x = [-0.9 -0.45 0 0.45 0.9]

    drawBox([x 0.85 0.55],...
        [0.045 0.045 1.1],[0.95 0.7 0.05]);

end

for y = [-0.1 0.3 0.7]

    drawBox([-0.95 y 0.55],...
        [0.045 0.045 1.1],[0.95 0.7 0.05]);

end

%% CONTROL PANEL

drawBox([0.85 -0.65 0.35],...
    [0.25 0.20 0.70],[0.15 0.25 0.35]);

drawBox([0.85 -0.65 0.73],...
    [0.18 0.02 0.12],[0.05 0.65 0.15]);

text(0.85,-0.65,0.88,'PLC PANEL',...
    'HorizontalAlignment','center',...
    'FontWeight','bold');

%% VISION CAMERA

drawBox([0.55 -0.25 0.85],...
    [0.14 0.12 0.12],[0.05 0.20 0.80]);

plot3([0.55 0.55],[-0.25 0.25],[0.85 0.15],...
    'b--','LineWidth',1.5);

text(0.55,-0.25,1.0,'VISION CAMERA',...
    'HorizontalAlignment','center');

%% PROXIMITY SENSOR

[xs,ys,zs] = sphere(15);

surf(xs*0.06-0.15,...
    ys*0.06-0.15,...
    zs*0.06+0.8,...
    'FaceColor','g','EdgeColor','none');

text(-0.15,-0.15,0.95,'PROXIMITY SENSOR');

%% ROBOT BASE

[X,Y,Z] = cylinder(0.18,40);

Z = Z*0.20;

surf(X,Y,Z,...
    'FaceColor',[0.12 0.12 0.12],...
    'EdgeColor','none');

[X,Y,Z] = cylinder(0.12,40);

Z = Z*0.18+0.20;

surf(X,Y,Z,...
    'FaceColor',[0.90 0.35 0.03],...
    'EdgeColor','none');

%% INVERSE KINEMATICS

x = tool(1);
y = tool(2);
z = tool(3);

q1 = atan2(y,x);

r = sqrt(x^2+y^2);
dz = z-shoulderZ;

D = (r^2+dz^2-L1^2-L2^2)/(2*L1*L2);

D = max(-1,min(1,D));

q3 = -acos(D);

q2 = atan2(dz,r)-...
    atan2(L2*sin(q3),L1+L2*cos(q3));

%% JOINT POSITIONS

shoulder = [0 0 shoulderZ];

elbowR = L1*cos(q2);
elbowZ = shoulderZ+L1*sin(q2);

wristR = elbowR+L2*cos(q2+q3);
wristZ = elbowZ+L2*sin(q2+q3);

elbow = [elbowR*cos(q1),...
         elbowR*sin(q1),elbowZ];

wrist = [wristR*cos(q1),...
         wristR*sin(q1),wristZ];

%% UPPER ARM

plot3([shoulder(1) elbow(1)],...
    [shoulder(2) elbow(2)],...
    [shoulder(3) elbow(3)],...
    'Color',[0.90 0.35 0.03],...
    'LineWidth',22);

%% FOREARM

plot3([elbow(1) wrist(1)],...
    [elbow(2) wrist(2)],...
    [elbow(3) wrist(3)],...
    'Color',[0.90 0.35 0.03],...
    'LineWidth',16);

%% JOINTS

points = [shoulder;elbow;wrist];

scatter3(points(:,1),points(:,2),points(:,3),...
    200,[0.12 0.12 0.12],'filled');

scatter3(wrist(1),wrist(2),wrist(3),...
    180,[0.70 0.70 0.70],'filled');

%% GRIPPER BODY

gripperBottom = wrist+[0 0 -0.08];

plot3([wrist(1) gripperBottom(1)],...
    [wrist(2) gripperBottom(2)],...
    [wrist(3) gripperBottom(3)],...
    'k','LineWidth',10);

%% GRIPPER FINGERS

fingerX = gap/2;

for side = [-1 1]

    fx = wrist(1)+side*fingerX;

    plot3([fx fx],...
        [wrist(2) wrist(2)],...
        [wrist(3)-0.06 wrist(3)-0.18],...
        'Color',[0.70 0.70 0.70],...
        'LineWidth',7);

end

%% OBJECT ATTACHMENT

if carrying

    objectPosition = [tool(1),tool(2),tool(3)-0.23];

else

    objectPosition = obj;

end

drawCube(objectPosition,0.10);

%% STATUS DISPLAY

if carrying

    status = 'OBJECT: ATTACHED';

else

    status = 'GRIPPER: OPEN';

end

text(-0.95,0.85,1.30,status,...
    'FontSize',12,...
    'FontWeight','bold',...
    'BackgroundColor','white');

camlight;
lighting gouraud;

drawnow;

end

%% =========================================
%% BOX FUNCTION
%% =========================================

function drawBox(p,s,color)

x = p(1);
y = p(2);
z = p(3);

a = s(1)/2;
b = s(2)/2;
h = s(3)/2;

v = [
    x-a y-b z-h
    x+a y-b z-h
    x+a y+b z-h
    x-a y+b z-h
    x-a y-b z+h
    x+a y-b z+h
    x+a y+b z+h
    x-a y+b z+h
];

f = [
    1 2 3 4
    5 6 7 8
    1 2 6 5
    2 3 7 6
    3 4 8 7
    4 1 5 8
];

patch('Vertices',v,...
    'Faces',f,...
    'FaceColor',color,...
    'EdgeColor','k');

end

%% =========================================
%% TRANSPARENT BOX FUNCTION
%% =========================================

function drawTransparentBox(p,s,color)

x = p(1);
y = p(2);
z = p(3);

a = s(1)/2;
b = s(2)/2;
h = s(3)/2;

v = [
    x-a y-b z-h
    x+a y-b z-h
    x+a y+b z-h
    x-a y+b z-h
    x-a y-b z+h
    x+a y-b z+h
    x+a y+b z+h
    x-a y+b z+h
];

f = [
    1 2 3 4
    5 6 7 8
    1 2 6 5
    2 3 7 6
    3 4 8 7
    4 1 5 8
];

patch('Vertices',v,...
    'Faces',f,...
    'FaceColor',color,...
    'FaceAlpha',0.12,...
    'EdgeColor',color,...
    'EdgeAlpha',0.7,...
    'LineWidth',1.5);

end

%% =========================================
%% CUBE FUNCTION
%% =========================================

function drawCube(p,s)

x = p(1);
y = p(2);
z = p(3);

v = [
    -1 -1 -1
     1 -1 -1
     1  1 -1
    -1  1 -1
    -1 -1  1
     1 -1  1
     1  1  1
    -1  1  1
]*s/2;

v = v+[x y z];

f = [
    1 2 3 4
    5 6 7 8
    1 2 6 5
    2 3 7 6
    3 4 8 7
    4 1 5 8
];

patch('Vertices',v,...
    'Faces',f,...
    'FaceColor',[0.05 0.35 0.95],...
    'EdgeColor','black');

end