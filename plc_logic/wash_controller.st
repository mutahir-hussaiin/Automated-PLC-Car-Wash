(* Vendor-neutral reference logic. Translate into the selected Festo CODESYS project.
   Safety functions belong in an appropriately rated hardwired/safety PLC circuit. *)
TYPE E_WashStep : (IDLE, PREWASH, SOAP, BRUSH, RINSE, DRY, EXITING, FAULT); END_TYPE

VAR_INPUT
    StartPB, StopPB, ResetPB : BOOL;
    SafetyChainHealthy : BOOL; (* feedback only; hardwired chain removes hazardous energy *)
    EntrySensor, ZonePrewash, ZoneSoap, ZoneBrush : BOOL;
    ZoneRinse, ZoneDry, ExitSensor : BOOL;
    SumpLow, SumpHigh : BOOL;
    ConveyorOL, BrushOL, PumpOL : BOOL;
    SimMode : BOOL;
END_VAR
VAR_OUTPUT
    Conveyor, PrewashPump, SoapValve, BrushMotor : BOOL;
    RinsePump, Dryer, ReclaimTransfer, FreshTopupValve : BOOL;
    FaultActive : BOOL;
END_VAR
VAR
    Step : E_WashStep := IDLE;
    StartEdge : R_TRIG;
    PrewashTimer, SoapTimer, BrushTimer : TON;
    RinseTimer, DryTimer, ExitTimer : TON;
    FaultCause : WORD := 0;
    RunPermissive : BOOL;
END_VAR

(* Configure PT values for the physical line. Illustrative values only. *)
StartEdge(CLK := StartPB);
RunPermissive := SafetyChainHealthy AND NOT StopPB AND
                 NOT ConveyorOL AND NOT BrushOL AND NOT PumpOL;

(* Fault priorities; latch until operator reset after safe conditions are restored. *)
IF NOT SafetyChainHealthy THEN FaultCause := 1; Step := FAULT; END_IF;
IF ConveyorOL THEN FaultCause := 2; Step := FAULT; END_IF;
IF BrushOL THEN FaultCause := 3; Step := FAULT; END_IF;
IF PumpOL THEN FaultCause := 4; Step := FAULT; END_IF;
IF StopPB AND Step <> IDLE THEN FaultCause := 5; Step := FAULT; END_IF;

PrewashTimer(IN := Step = PREWASH, PT := T#45s);
SoapTimer(IN := Step = SOAP, PT := T#45s);
BrushTimer(IN := Step = BRUSH, PT := T#45s);
RinseTimer(IN := Step = RINSE, PT := T#45s);
DryTimer(IN := Step = DRY, PT := T#45s);
ExitTimer(IN := Step = EXITING, PT := T#45s);
IF PrewashTimer.Q OR SoapTimer.Q OR BrushTimer.Q OR RinseTimer.Q OR
   DryTimer.Q OR ExitTimer.Q THEN FaultCause := 6; Step := FAULT; END_IF;

IF Step = IDLE AND StartEdge.Q AND RunPermissive AND EntrySensor THEN
    Step := PREWASH;
END_IF;

(* CASE ensures one state transition at most per scan. Zone inputs must be
   distinct/indexed and debounced; tune the timeout for each actual zone. *)
CASE Step OF
    PREWASH: IF ZonePrewash THEN Step := SOAP; END_IF;
    SOAP: IF ZoneSoap THEN Step := BRUSH; END_IF;
    BRUSH: IF ZoneBrush THEN Step := RINSE; END_IF;
    RINSE: IF ZoneRinse THEN Step := DRY; END_IF;
    DRY: IF ZoneDry THEN Step := EXITING; END_IF;
    EXITING: IF ExitSensor THEN Step := IDLE; FaultCause := 0; END_IF;
END_CASE;

IF Step = FAULT AND ResetPB AND SafetyChainHealthy AND NOT StopPB AND
   NOT ConveyorOL AND NOT BrushOL AND NOT PumpOL THEN
    Step := IDLE;
    FaultCause := 0;
END_IF;

FaultActive := (Step = FAULT);
(* Fail-quiet commanded outputs. Physical safety contactor independently gates energy. *)
Conveyor := RunPermissive AND NOT FaultActive AND
            (Step = PREWASH OR Step = SOAP OR Step = BRUSH OR Step = RINSE OR Step = DRY OR Step = EXITING);
PrewashPump := RunPermissive AND NOT FaultActive AND (Step = PREWASH) AND NOT SumpLow;
SoapValve := RunPermissive AND NOT FaultActive AND (Step = SOAP);
BrushMotor := RunPermissive AND NOT FaultActive AND (Step = BRUSH);
RinsePump := RunPermissive AND NOT FaultActive AND (Step = RINSE) AND NOT SumpLow;
Dryer := RunPermissive AND NOT FaultActive AND (Step = DRY);
ReclaimTransfer := RunPermissive AND NOT FaultActive AND NOT SumpLow AND NOT SumpHigh;
FreshTopupValve := RunPermissive AND NOT FaultActive AND SumpLow AND NOT SumpHigh;

(* SimMode intentionally does not grant output authority. Bind simulation writes to
   test inputs only and require external mode selection/interlocks for any HIL output. *)
