clc;
clear;
close all;

%% Part1.1: Dual Cycle Sweep & Optimal Compression Ratio
% Defining Constants
k=1.4;
cp=1.005; 
cv=0.718;
R=cp-cv;

%Defining Intake Values
P1=100; % kPa
T1=300; % K
alpha=1.7; % P3/P2
cutoff=0.05; 

r_test=12:0.01:18; 
c=1;

for i=1:length(r_test)
    r=r_test(i);
    
    %Temps for states 2 and 3
    T2=T1*r^(k-1);
    T3=alpha*T2;
    
    %State 4 temp (T_max)
    beta=1+cutoff*(r-1); 
    T4=beta*T3; 
    
    %Apply the 2500K limit
    if T4<=2500
        %Calculate total heat in directly
        q_in=cv*(T3-T2)+cp*(T4-T3);
        
        r_valid(c)=r;
        q_in_arr(c)=q_in;
        t_max_arr(c)=T4;
        
        c=c+1; 
    end
end

%Get the max valid ratio
[r_opt, idx] = max(r_valid);
q_opt = q_in_arr(idx);
t_opt = t_max_arr(idx);

%Display results
fprintf('Optimal r: %.2f\n', r_opt);
fprintf('Total Qin: %.2f kJ/kg\n', q_opt);
fprintf('Max Temp: %.2f K\n', t_opt);


%% Part 1.2: P-v Diagram for Otto, Diesel, and Dual Cycles
%Defining Paameters
r=r_opt; 
qin=q_opt;
alpha=1.7; 

%State 1 & 2 (General)
v1=R*T1/P1; 
v2=v1/r;
T2=T1*r^(k-1);
P2=P1*r^k;

%Process 1-2 (Shared Isentropic Compression)
v_12=linspace(v1, v2, 100);
P_12=P1.*(v1./v_12).^k;


%OTTO CYCLE
T3_otto=T2+(qin/cv);
P3_otto=P2*(T3_otto/T2);
v_34_otto=linspace(v2,v1,100);
P_34_otto=P3_otto.*(v2./v_34_otto).^k;

%Final Values For Otto Cycle
v_otto=[v_12,v_34_otto,v1];
P_otto=[P_12,P_34_otto,P1];



%DIESEL CYCLE
T3_diesel =T2+(qin/cp);
v3_diesel= v2*(T3_diesel/T2);
%Process 3-4: Diesel Expansion
v_34_diesel=linspace(v3_diesel,v1,100);
P_34_diesel=P2.*(v3_diesel./v_34_diesel).^k;
P4_diesel=P2*(v3_diesel/v1)^k;

%Final Values For Diesel Cycle
v_diesel=[v_12,v_34_diesel,v1];
P_diesel=[P_12,P_34_diesel,P1];



%DUAL CYCLE
T3_dual=alpha*T2;
P3_dual=alpha*P2;
qin_v=cv*(T3_dual -T2); 
T4_dual=T3_dual+((qin-qin_v)/cp); 
v4_dual =v2*(T4_dual/T3_dual);
%Process 4-5: Dual Expansion
v_45_dual=linspace(v4_dual,v1,100);
P_45_dual=P3_dual.*(v4_dual./v_45_dual).^k;
P5_dual=P3_dual *(v4_dual/v1)^k;

%Final Values For Dual Cycle
v_dual=[v_12,v2,v_45_dual,v1];
P_dual=[P_12,P3_dual,P_45_dual,P1];


%Plotting
figure(1);
clf;
hold on;
grid on;

plot(v_otto, P_otto,'r','LineWidth',1.5);
plot(v_diesel, P_diesel,'g','LineWidth',2.5);
plot(v_dual, P_dual,'b','LineWidth',1);

%Labeling
xlabel('Specific Volume (v) [m^3/kg]');
ylabel('Pressure (P) [kPa]');
title('P-v Diagram Comparison');
legend('Otto Cycle', 'Diesel Cycle', 'Dual Cycle');
hold off;


%% Part2: Atkinson Cycle
% Given values
r_e=17;

%ATKINSON CYCLE CALCULATIONS
%Working backward from State 4
P3_atk=P1*(r_e)^k;
T3_atk=T2*(r_e/r)^k;

% Heat Input (Constant Volume)
qin_atk=cv*(T3_atk-T2);

%State 4
v4_atk=v2*r_e;
T4_atk=T1*(r_e/r);

%Process 3-4: Expansion Curve
v_34_atk=linspace(v2,v4_atk,100);
P_34_atk=P3_atk.*(v2./v_34_atk).^k;

%Performance Calculations
qout_atk=cp*(T4_atk-T1); 
w_net_atk=qin_atk-qout_atk;
etta_th_atk=(w_net_atk/qin_atk)*100; 

%Final Values For Atkinson Cycle
v_atk=[v_12, v2, v_34_atk, v1];
P_atk=[P_12, P3_atk, P_34_atk, P1];

%Plotting
figure(2);
clf;
hold on;
grid on;
plot(v_atk, P_atk, 'm', 'LineWidth', 1.5);

xlabel('Specific Volume (v) [m^3/kg]');
ylabel('Pressure (P) [kPa]');
title('Atkinson Cycle P-v Diagram');
legend('Atkinson Cycle');
hold off;

fprintf('--- Atkinson Cycle Results ---\n');
fprintf('Heat Input (Qin): %.2f kJ/kg\n', qin_atk);
fprintf('Net Work (W_net): %.2f kJ/kg\n', w_net_atk);
fprintf('Thermal Efficiency: %.2f%%\n', etta_th_atk); 


%% Part3:Engine of Volkswagen 2.0 TSI (EA888): 2.0L 4-cylinder
%Defining Parameters
Vd=0.002;      %m^3
nR=2;          %4-stroke
etta_v=0.9;    %given
R_air=0.287;

%air density using state 1
rho_air=P1/(R_air*T1); %kg/m^3

N=linspace(1000,6000,100); %RPM

%mass flow rate (g/s)
m_dot=etta_v*rho_air*Vd.*(N ./(60 * nR)) *1000; 

%Vehicle speed
r=0.3;  %tire radius in m
fd=4.0; %final drive
gears=[3.5, 2.0, 1.4, 1.0, 0.8];

figure(3);
clf; 

%Plotting Mass flow
subplot(1,2, 1);
plot(N,m_dot,'r','LineWidth',2);
grid on;
xlabel('RPM');
ylabel('Air Mass Flow (g/s)');
title('Mass Flow vs RPM');

% Plotting Speed vs Gears
subplot(1,2,2);
hold on;
grid on;

for i = 1:length(gears)
    %conversion to km/h
    v_veh = (N./(gears(i)*fd)).*(2*pi*r)*0.06;
    plot(N,v_veh,'LineWidth',2); 
end

xlabel('RPM');
ylabel('Speed (km/h)');
title('Speed in Different Gears');
legend('1st', '2nd', '3rd', '4th', '5th', 'Location', 'northwest');
hold off;


%% Part4.1: Valve Lift & Compressible Flow

theta=0:720; %4-stroke cycle (Degree)

%Maximum Lift=10mm
for i=1:length(theta)
    %Intake valve (opens at 350, closes at 580)
    if theta(i)>=350 && theta(i)<= 580
        in_lift(i)=10* sin(pi*(theta(i)-350)/230);
    else
        in_lift(i)=0; 
    end
    
    %Exhaust valve (opens at 140, closes at 370)
    if theta(i)>= 140 && theta(i)<=370
        ex_lift(i) =10*sin(pi*(theta(i)-140)/230);
    else
        ex_lift(i)=0; 
    end
end

figure(4); 
clf;
plot(theta, ex_lift, 'r', 'LineWidth', 1);
hold on;
plot(theta, in_lift, 'b', 'LineWidth', 1);
grid on;
xlabel('Crank Angle (degrees)'); 
ylabel('Valve Lift (mm)');
title('Valve Lift Profile');
legend('Exhaust', 'Intake');
xlim([0 720]);
hold off;


%% Part4.2: Compressible Flow
%Assuming Pt is downstream pressure (Pb) and Tt is upstream temp (Tu)
Pb=105; %kPa
Tu=300; %K
k=1.4;
R_gas=0.287;   %kJ/kg.K
cp_gas=1005;   %J/kg.K
A_valve=0.001; %Effective Valve Area (m^2)

Pu=linspace(105, 250, 100); %Different Upstream Pressure
Vt=zeros(size(Pu));
m_dot=zeros(size(Pu));

%Critical Pressure Ratio
r_crit=(2/(k+1))^(k/(k-1)); 

for i =1:length(Pu)
    
    %Checking If Flow is Choked Or Not
    if (Pb/Pu(i))>r_crit
        
        %Subsonic
        T_throat=Tu *(Pb/Pu(i))^((k-1)/k);
        Vt(i)=sqrt(2*cp_gas*(Tu- T_throat));
        
        m_dot(i)=((Pb*1000)/(287*T_throat))* A_valve*Vt(i);
        
    else
        
        %Choked/Sonic
        P_throat=Pu(i)*r_crit;
        T_throat=Tu*(2/(k+1));
        
        Vt(i)=sqrt(k*287*T_throat); 
        
        m_dot(i)=((P_throat*1000)/(287*T_throat))*A_valve*Vt(i);
        
    end
end

figure(5);
clf;
% Velocity Plot
subplot(2,1,1);
plot(Pu, Vt,'b','LineWidth',2);
hold on;
xline(Pb/r_crit,'r','Sonic Boundary'); 
grid on;
ylabel('Throat Velocity (m/s)');
title('Flow Characteristics vs Upstream Pressure');
hold off;

% Mass Flow Plot
subplot(2,1, 2);
plot(Pu, m_dot*1000,'b','LineWidth',2); %g/s
hold on; 
xline(Pb/r_crit,'r','Sonic Boundary');
grid on;
xlabel('Upstream Pressure P_u (kPa)');
ylabel('Mass Flow (g/s)');
hold off;