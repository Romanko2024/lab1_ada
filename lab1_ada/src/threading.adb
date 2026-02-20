with Ada.Text_IO;

procedure Threading is
   Thread_Count : constant Integer := 20;

   type Stop_Flags is array (1 .. Thread_Count) of Boolean;
   pragma Atomic_Components (Stop_Flags);

   can_stop : Stop_Flags := (others => False);

   task type break_thread;

   task type main_thread is
      --  тут передача в потік
      entry Start (Id : Integer; Step : Long_Long_Integer);
   end main_thread;

   task body break_thread is
   begin
      for I in 1 .. Thread_Count loop
         --тут
         delay 0.15;
         can_stop (I) := True;
      end loop;
   end break_thread;

   task body main_thread is
      My_Id    : Integer;
      My_Step  : Long_Long_Integer;
      sum      : Long_Long_Integer := 0;
      elements : Long_Long_Integer := 0;
   begin
      accept Start (Id : Integer; Step : Long_Long_Integer) do
         My_Id := Id;
         My_Step := Step;
      end Start;

      loop
         sum := sum + (elements * My_Step);
         elements := elements + 1;
         exit when can_stop (My_Id);
      end loop;

      Ada.Text_IO.Put_Line ("Thread " & My_Id'Img &
                            ": Sum =" & sum'Img &
                            ", Elements =" & elements'Img);
   --                         
   exception
      when others =>
         Ada.Text_IO.Put_Line ("Thread " & My_Id'Img & " crashed (Overflow)!");
   end main_thread;

   b1      : break_thread;
   Threads : array (1 .. Thread_Count) of main_thread;

begin
   for I in 1 .. Thread_Count loop
      Threads (I).Start (I, Long_Long_Integer (I));
   end loop;
end Threading;