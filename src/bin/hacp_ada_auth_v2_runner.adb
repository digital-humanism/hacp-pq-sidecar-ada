-- SPDX-License-Identifier: AGPL-3.0-or-later
--
-- HUMANIST / HACP
-- Component: hacp-pq-sidecar-ada
--
-- This file is available under two licensing paths:
--   1. GNU Affero General Public License v3.0 or later.
--   2. A separate commercial license.
--
-- See LICENSE.md and COMMERCIAL.md for details.
--
-- Commercial licensing inquiries:
-- digital.humanism.collective@protonmail.com

--  hacp-ada-auth-v2-runner — Authorization-v2 successor test runner.
--  Protocol v1 stdin/stdout JSON lines.
--
--  This binary is additive and does not replace the canonical Core runner.

with Ada.Text_IO;           use Ada.Text_IO;
with Ada.Exceptions;
with Hacp.Json;             use Hacp.Json;
with Hacp.Evaluate;         use Hacp.Evaluate;

procedure Hacp_Ada_Auth_V2_Runner is

   Test_Pubkey_Hex : constant String :=
     "e6254f4ce3169d7e47fc3324e408b2a99c22b829150f8a8e4b1ecc948c682fe5a2f4fb6ec3d87a1e2524dc016bddc8238f09d77f7e8e066af4b97dea9eab47545458211e87e127efe4ba7c660aeddd4239f54c67e938b9e618b4a4df8d5caf168613762b0b6a0f16633414f36583db4e8f06244905bbac4da1f9da44bb0cc092e18d1defa5eee16783bbc257a3f8805f657ebeee94154641280cae400cb550eb75333f6ae2de8e461e0231e6ebb80a6321550be910d7bf39500b5702f981489e09ca72e146cf049da8090e4052c5e5adfe5334d5c56c972cacc62ed6cf425977628658c273a211aeee11f7144308c87842d9f6f20ab592ada802de62a3cd595d3b49a13e2b09eb31a8394d73c427cfde182e7bde141a1fb90a3ae5ca00f29e4ab466c716e351ae7a5a433b82e1ada35f02a8dc48bd8e1759b1b1596f5de8f633bb1165c84718787b412de3fae8827ac634f9289cfc0f2cf520d0e17f4a1cf12baf9fe69d3796bef517b085ccd9813a24422e9b5926a91abb25a2972f9c0c1055704a520673593a5a456b2fa721f32a6d21e51f2e8f11f99449d8a48557b7c479241eec0ba3c5522803a7f6101151035ccf1f9e62313f3cc8df27377d39bd1083f7d080b8cdf27b2000407b0f6e89fc5c5121032865326435a6327125592e36b4e48e08cc15960cd89569e5cdbab325960f36d842c9d94616a64543a21f6243d10052cce5618f4b8bcd843267af3194e4bda253ec8347b669714b1ea7f24a203cbb5eeaefcb93c375e068da523ec9cff298cba91b4ad998fb86a832b9e2d23c88c1e90344576d4c149d387bd5cc73608fc3acc3732abd22e906bced9ad74e26d11628c928fb42a835516eee79015df440156d73c675827b6e25546510403ca6767d03339c0f53e2596d6efba642e7b761a78de16a550a819108a1d9deea476bafd47e3f3d2af0a7e6659bff705a50f8a962333e69ab52a9336411b798ec092d7d755831eb0a186768f90ca11d4970e5f11f220c4f86d8a7cb271bc06a602f285bfd0c50b278e4922cf1c90506643f9f4c27937e9720fd2cc6d7135eb7c4251557ce1438b257f1dc0b5bc9ecc598618de446e2e647b9561bc694b7986007326ee416d052dabe84b5e1955927321de6a5721a3089b0c508903db2d23985aa2fea74bc90dd10911c43a0bdd31ee699feac7b262e637a1f3cf45b845bf199e929e132a351604ddd7e0cdd6787266531a1dd5079ad0c2256b8825cc98b737a414375f0de755bee21b224c47c391a2cd29a8114b157abdde8652a76f5aa010ac7f43a37aa6cd2aefa9a7c1d6b432e5b17b069c235d84a47aa56831172422d8d97f8eb073223cefb9fc6cafc6d0714e8616d8e6256a389a9b538730daedfd6c350405ecdc5e9289a879c9c3d3a65d008040c7f91821baf076849e2b30542e25e0c0345ba94755929f0128d6f614516144c62e0acc7488e4987c1725e9e7d19f56052849fcfeada574590e9c511bcdcd16b52d8f73fe7e1aa05a736d4c04dafd413eef0016c70d3e5c3045a8ce17b815b4ab35f3c14e6036eeaf99a396250bff8d1e082a402334ebad2c651eee83fa8a486542d8013c8856591bb988b80de5c3c1dac9b29b3b31c065c6b29e7003c7d5a1b539381a862653fb864df5fa50706462b627c918e5a480653bcff47bd238d1b155f275d57c0927ac194a728a54fa39acbec954a45abb05a544792cc071f0e7b7a781eedb6c1cd8bf0e96ae028699946e87d707a335461683aa4a24b2b630abcbf62f96207b8c8e99d2f318d1f86164d8139c3a5f47ff70545fa6f91f35a5f328b5101884e096017b87f3f9fad39887ef343b4fd4bc10b78e12d6d2206db046d6259e7c4e1ee8891c18d6147a990575204f547dcafe73c3047d482442a1bd46b37c738ec6e16569038ba8423b000eec331bf8dfed9fa3b69da98d5e3fa6cf6a80b2be33705aad4cb99e0d2ab62b693be45485750321a8983363bf85ecfba466cec02eb5cf97e3a1a6a716be1be0144a57f5f9a59a46ef5b6295f65c8d139caaa60bf819e1fa2ff98c865549b54f8e2d9ffad5648019a5c6303ca391ff0b20cd6aac1f6b37b7c4bbe1957f6ef1de0be01f4e1a5952d0f17c38647a5a2d7284e7a7a34f32fec3ba5a7f73c7ae81958a4818a70fef7487907d7ac768e4d97df77a9d967f1cca371c7519d39fa0ed9ed2cb2c19d8e71f03bb6411994bb3981d4863bd157d4b6b3673260a97de540b1b5feeeb63486038ed01ff998d92a47271f19cb40bdc1811b872ab9bd536279baf19e426d7122c13fad1a6c271a9331ab1da15895556284c9a3b6798161c57e0f334c93120fd985e30f8e236c592bb802871c7ef5f13888dd3d32643135ce9bfed3de83a1a4431e8c58d4647247b876f2d4f0f2da38faeb4bf88d4883ceada02d76413aae8a3546b01b2b75cc70ca1469854713659203b9595d41e3a2aa5d6a33404981ee30af79032c35a8ce3d16929e84ba6c6580e1138b4f4855ab22f66ec0cca9496c89e5466e2d0d141f3aa59dba9c69a15b1e71ef352b5fccb522b08a0ce23c20d2913cfee37ddb4e5465a3d9d6c186876af7393aab0fc52be1105adbe23b24b9e6a76f1bbfc3db201542b481ffbe5aa1d8f5616d3e141beaee8a278b053f8ba2af0e6f4e08c941ba946a95bab600ebda48bac0e9688bed32b5508765a6b8eb585fd19ae237599c1515ccde26b07e8ee3b5c562062dcc304b644a96f74efa00f65a13cbfe9bd398908407d4e3a08311e1847a1cf374932c218f12ecd0a7de33dea044a18469be5ed891e94417a167ea0fb0c829085c7635d69a84133e889de9f3a621041f5b0140dee2aa1ec7755030a4c1fcbe04d67c0bba8c160fd86b8fce892c03be27ddce2034fa42ffb7d06cda87a64b3d06088cae1ac13bebfae59b347f3d603b92bab3ed801f1737cdb304d7b4a23e1e8000cb033428d447c978f55c63a661822a059d7e501981700ccaafaa2e9a72b3a599abd81d69ea4c5004b3c2a8518404a2d557cf9fd4fb8de7e9ef28eacb2424a6bb1ed59aec0c21268765f05db391cb6b3eb6a2520b80a036b1cbc9fb8c9347e402f8e10617c85d3fbe31f060ce17eae43e5032311c6dd770a7ac051d9849a046bad1987642efdc2d96c2acfa581678f963a046e0e5527086c72b2b70ddcdd80c22781e660e21f1ca4a73a1249aba9c8e45f2ede810da6c9d17c580856abd5ffcbcee5e313f871078ea717e4c77c8d2729f8bd2f031a677ee957b93478a2e86e7281183ce0957ae30c69dc48ac731940eccbd75bfe39eab38c7f8fa87764233be68ea9c01952e67f14e2c0d384b29d9a85b9fd9e08f8926dcda2bc1d26d581c0e85f384cecdda582d70ef4e81f588be02fcceb5301f75e9942e3ad039459719e49d9b55acee550893f00055e9ae33d5cd79166baf246bb7726015d6d6dc090d223a3c30afad97e5856c15e46e85931d9ed96f2863bd29c03d8c3158dbd5e1a358827434a5270382b6ea057b6e2bdb34d21e918ca526573ca3bd5a344d070bd2cf51fd02b408d8bf6a20627bbbebddb78f5e5a2277c82accc138ab39a6821ab4d25d5ac0b94aac293b3b31c42a263aea8c0c5dcf0b08eb772883af327875f7b18a6299ed3937f5576889a4f6186db450e5";

   function Decision_Str (D : Decision_Kind) return String is
   begin
      case D is
         when Allow      => return "ALLOW";
         when Deny       => return "DENY";
         when Checkpoint => return "CHECKPOINT";
      end case;
   end Decision_Str;

   function Handle_Line
     (Line   : String;
      PK_Hex : String) return String
   is
      Req   : constant JSON_Value_Access := Parse (Line);
      Resp  : constant JSON_Value_Access := J_Obj;
      Ctx   : JSON_Value_Access;
      Input : constant JSON_Value_Access := Get (Req, "input");
      PID   : JSON_Value_Access;
      R     : Eval_Result;
   begin
      Ctx := Get (Req, "policy_context");

      if Ctx = null or else Is_Null (Ctx) then
         Ctx := Get (Input, "policy_context");
      end if;

      if Ctx = null or else Is_Null (Ctx) then
         Ctx := J_Obj;
      end if;

      R :=
        Hacp.Evaluate.Evaluate_Authorization_V2
          (Input, Ctx, PK_Hex);

      Insert (Resp, "protocol_version", J_Str ("1"));
      Insert (Resp, "decision", J_Str (Decision_Str (R.Decision)));

      declare
         RC : constant JSON_Value_Access := J_Arr;
      begin
         if R.Reason_Len > 0 then
            Append (RC, J_Str (Reason_Str (R)));
         end if;
         Insert (Resp, "reason_codes", RC);
      end;

      if R.AH_Len > 0 then
         Insert
           (Resp,
            "action_hash",
            J_Str (Action_Hash_Str (R)));
      end if;

      PID := Get (Input, "provenance_event");

      if PID /= null and then not Is_Null (PID) then
         declare
            EID : constant JSON_Value_Access :=
              Get (PID, "event_id");
         begin
            if EID /= null and then not Is_Null (EID) then
               Insert (Resp, "provenance_id", Clone (EID));
            end if;
         end;
      end if;

      return Serialize (Resp);
   end Handle_Line;

begin
   loop
      declare
         Line : constant String := Get_Line;
      begin
         if Line'Length > 0 then
            begin
               Put_Line (Handle_Line (Line, Test_Pubkey_Hex));
            exception
               when E : others =>
                  Put_Line
                    (Standard_Error,
                     "{""error"":""EVALUATE_ERROR"",""message"":""" &
                     Ada.Exceptions.Exception_Message (E) &
                     """}");
            end;
         end if;
      end;
   end loop;

exception
   when End_Error => null;

end Hacp_Ada_Auth_V2_Runner;