import { NextResponse } from 'next/server'
import { supabaseAdmin, requireSuperAdmin } from '@/lib/supabase'

export async function PATCH(req: Request, { params }: { params: { id: string } }) {
  try {
    await requireSuperAdmin(req)
    const { is_active, role } = await req.json()

    const { data, error } = await supabaseAdmin
      .from('profiles')
      .update({ is_active, role })
      .eq('id', params.id)
      .select()
      .single()

    if (error) throw error

    return NextResponse.json({ success: true, profile: data })
  } catch (error: any) {
    return NextResponse.json({ error: error.message }, { status: 400 })
  }
}
