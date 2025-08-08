program TTej1;

const
  FACT_CONV = 1000;
  MAX = 100;
  NO_BOTELLA = 255;

type
  st20 = string[20];

  TRBod = record
    nom: st20;
    variedad, cant: word;
    zona, comerc: byte;
  end;

  TRHis = record
    nom: st20;
    cantGr, cantFrac: word;
  end;

  TABod = file of TRBod;
  TAHis = file of TRHis;
  TVZonas = array[1..MAX] of word;

procedure reiniciaVec(var V: TVZonas);
var
  i: byte;
begin
  for i:= 1 to MAX do
    V[i]:= 0;
end;

function maxZona(V: TVZonas): byte;
var
  i, maxZ: byte;
  maxB: word;
begin
  maxB:= 0;
  maxZ:= NO_BOTELLA;
  for i:= 1 to MAX do
    if V[i] > maxB then
      begin
        maxB:= V[i];
        maxZ:= i - 1
      end;
  maxZona:= maxZ;
end;

procedure enfrentaYLista(var ABod: TABod, var AHis: TAHis; var V: TVZonas; nombre: st20);
var
  RB: TRBod;
  RH, RAux: TRHis;
  temp: TAHis;
  totLit, totBot, varAct: word;
  maxZ: byte;
  nomAct: st20;
begin
  assign(temp, 'temp.dat');
  reset(ABod);
  reset(AHis);
  rewrite(temp);
  read(ABod, RB);
  read(AHis, RH);
  writeln('Produccion 2024 de vinos');
  while (not eof(ABod)) or (not eof(AHis)) do
    if RB.nom = RH.nom then
      begin
        writeln('BODEGA: ',RB.nom);
        writeln('Variedad Total litros a granel Total botellas fraccionado');
        reiniciaVec(V);
        while RB.nom = RH.nom do
          begin
            totLit:= 0;
            totBot:= 0;
            varAct:= RB.variedad;
            while (varAct = RB.variedad) and (RB.nom = RH.nom) do
              begin
                if RB.comerc = 1 then
                  begin
                    totLit:= totLit + RB.cant;
                    RH.cantGr:= RH.cantGr + RB.cant / FACT_CONV;
                  end
                else
                  begin
                    V[RB.zona]:= V[RB.zona] + RB.cant;
                    totBot:= totBot + RB.cant;
                    RH.cantFrac:= RH.cantFrac + RB.cant / FACT_CONV;
                  end;
                read(ABod, RB);
              end;
            writeln(varAct, totLit:8, totBot:8);
          end;
        maxZ:= maxZona(V);
        if maxZ <> NO_BOTELLA then
          writeln('Zona de mayor produccion de botellas: ',maxZona)
        else
          writeln('No hubo produccion de botellas.');
        writeln(temp, RH);
      end
    else
      if RB.nom < RH.nom then
        begin
          writeln('BODEGA: ', RB.nom);
          writeln('Variedad Total litros a granel Total botellas fraccionado');
          reiniciaVec(V);
          nomAct:= RB.nom;
          while nomAct = RB.nom do
            begin
              totLit:= 0;
              totBot:= 0;
              varAct:= RB.variedad;
              while (varAct = RB.variedad) and (nomAct = RB.nom) do
                begin
                  if RB.comerc = 1 then
                    totLit:= totLit + RB.cant;
                  else
                    begin
                      V[RB.zona]:= V[RB.zona] + RB.cant;
                      totBot:= totBot + RB.cant;
                    end;
                  read(ABod, RB);
                end;
              while(varAct, totLit:8, totBot:8);
              RAux.nom:= nomAct;
              RAux.cantGr:= totLit;
              RAux.cantFrac:= totBot;
            end;
          maxZ:= maxZona(V);
          if maxZ <> NO_BOTELLA then
            writeln('Zona de mayor produccion de botellas: ',maxZona)
          else
            writeln('No hubo produccion de botellas.');
          writeln(temp, RAux);
        end
      else
        begin
          write(temp, RH);
          read(AHis, RH);
        end;
  write(temp, RH); //CENTINELA
  close(temp);
  close(ABod);
  close(AHis);
  erase(AHis);
  rename(temp, nombre);
end;



begin
end.

