import { NextResponse } from 'next/server'
import { supabaseAdmin, requireSuperAdmin } from '@/lib/supabase'

export async function POST(req: Request) {
  try {
    const user = await requireSuperAdmin(req)
    const { telegram_handle, wholesaler_id } = await req.json()

    const { data, error } = await supabaseAdmin
      .from('channels')
      .insert({
        telegram_handle,
        wholesaler_id,
        is_active: true,
        created_by: user.id
      })
      .select()
      .single()

    if (error) throw error

    return NextResponse.json({ success: true, channel: data })
  } catch (error: any) {
    return NextResponse.json({ error: error.message }, { status: 400 })
  }
}
