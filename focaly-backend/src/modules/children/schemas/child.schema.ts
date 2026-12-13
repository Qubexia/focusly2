import { Prop, Schema, SchemaFactory } from '@nestjs/mongoose';
import { HydratedDocument, SchemaTypes } from 'mongoose';

export type ChildDocument = HydratedDocument<Child>;

/**
 * A child profile inside a parent's account. Children have no login of their
 * own: the parent manages their subjects and timetable and gets the reminders.
 */
@Schema({ timestamps: true, collection: 'children' })
export class Child {
  @Prop({ type: SchemaTypes.ObjectId, required: true, index: true })
  parentUserId!: string;

  @Prop({ type: String, required: true, trim: true, maxlength: 60 })
  name!: string;

  /** Free text such as "Grade 5" or "الصف الثالث". */
  @Prop({ type: String, default: null, trim: true, maxlength: 40 })
  grade!: string | null;

  @Prop({ type: String, default: null })
  color!: string | null;

  /** Icon key chosen in the app. */
  @Prop({ type: String, default: null })
  avatar!: string | null;

  @Prop({ type: Boolean, default: false })
  isArchived!: boolean;

  createdAt!: Date;
  updatedAt!: Date;
}

export const ChildSchema = SchemaFactory.createForClass(Child);

ChildSchema.index({ parentUserId: 1, isArchived: 1 });
