import { serve } from "https://deno.land/std@0.208.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2.39.0";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Methods": "POST, GET, OPTIONS",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
};

serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const supabaseUrl = Deno.env.get("SUPABASE_URL")!;
    const supabaseServiceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
    const supabase = createClient(supabaseUrl, supabaseServiceKey);

    const {
      title,
      body,
      userIds,
      notificationType = "announcement",
    } = await req.json();

    if (!title || !body) {
      return new Response(
        JSON.stringify({ success: false, error: "title and body are required" }),
        {
          status: 400,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        }
      );
    }

    let notifications: any[] = [];

    if (userIds && Array.isArray(userIds) && userIds.length > 0) {
      notifications = userIds.map((uid: string) => ({
        user_id: uid,
        title,
        body,
        type: notificationType,
        is_read: false,
      }));
    } else {
      const { data: allUsers, error } = await supabase
        .from("users")
        .select("id")
        .eq("is_active", true);

      if (error) throw error;

      notifications = (allUsers ?? []).map((u: { id: string }) => ({
        user_id: u.id,
        title,
        body,
        type: notificationType,
        is_read: false,
      }));
    }

    if (notifications.length === 0) {
      return new Response(
        JSON.stringify({
          success: true,
          message: "No active users found",
          count: 0,
        }),
        { headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    const { data, error } = await supabase
      .from("notifications")
      .insert(notifications)
      .select();

    if (error) throw error;

    return new Response(
      JSON.stringify({
        success: true,
        count: data?.length ?? 0,
        message: "Notifications saved. Apps will receive via Realtime.",
      }),
      { headers: { ...corsHeaders, "Content-Type": "application/json" } }
    );
  } catch (error) {
    const err = error as Error;
    console.error("send-notification error:", err.message);
    return new Response(
      JSON.stringify({ success: false, error: err.message }),
      {
        status: 500,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      }
    );
  }
});
